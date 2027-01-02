import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/home_place.dart';

/// Where Google sign-in returns to the app. The scheme is registered in
/// AndroidManifest.xml and Info.plist, and the address must be on the
/// redirect allow list in Supabase Auth.
const authCallbackUrl = 'com.aifexis.koooi://login-callback';

/// Signed-in user as the app needs it.
class AuthUser {
  const AuthUser({required this.id, this.email});
  final String id;
  final String? email;
}

class Profile {
  const Profile({
    required this.displayName,
    required this.homeName,
    required this.locale,
    required this.onboarded,
  });

  final String? displayName;

  /// Home town, or the district chosen before homes could be anywhere.
  final String? homeName;
  final String locale;

  /// Name, home and current terms and privacy accepted.
  final bool onboarded;
}

enum AuthFailure { unavailable, invalidCode, tooMany, google, generic }

class SignInException implements Exception {
  const SignInException(this.failure);
  final AuthFailure failure;
}

/// Everything the account screens need from the backend. Business rules
/// (who may read or change what) stay in the database.
abstract class AuthRepository {
  bool get available;
  Stream<AuthUser?> userChanges();
  AuthUser? get currentUser;
  Future<void> sendCode(String email, {required String locale});
  Future<void> verifyCode(String email, String code);

  /// Opens Google's sign-in page in the browser. The session arrives later
  /// through [userChanges], when the browser returns to the app.
  Future<void> signInWithGoogle();

  /// Fires when a Google sign-in comes back without a session, for example
  /// because the angler cancelled it.
  Stream<void> get googleFailures;
  Future<void> signOut();

  /// Permanently deletes the signed-in account, its diary and photos
  /// through the delete-account Edge Function, then signs out. Throws
  /// [DeleteRefused] when the server says no.
  Future<void> deleteAccount();

  /// Everything Koooi holds about the signed-in person, as JSON text.
  Future<String> exportData();
  Future<Profile> fetchProfile();
  Future<bool> requiresAdultConfirmation();

  /// Saves the profile; a null [home] keeps the one already saved.
  Future<void> saveProfile({
    required String displayName,
    required HomePlace? home,
    required String locale,
    required bool firstRun,
    bool adultConfirmed = false,
  });
}

/// Used when the app is built without Supabase settings.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();
  @override
  bool get available => false;
  @override
  Stream<AuthUser?> userChanges() => Stream.value(null);
  @override
  AuthUser? get currentUser => null;
  Never _fail() => throw const SignInException(AuthFailure.unavailable);
  @override
  Future<void> sendCode(String email, {required String locale}) async =>
      _fail();
  @override
  Future<void> verifyCode(String email, String code) async => _fail();
  @override
  Future<void> signInWithGoogle() async => _fail();
  @override
  Stream<void> get googleFailures => const Stream.empty();
  @override
  Future<void> signOut() async {}
  @override
  Future<void> deleteAccount() async => _fail();
  @override
  Future<String> exportData() async => _fail();
  @override
  Future<Profile> fetchProfile() async => _fail();
  @override
  Future<bool> requiresAdultConfirmation() async => _fail();
  @override
  Future<void> saveProfile({
    required String displayName,
    required HomePlace? home,
    required String locale,
    required bool firstRun,
    bool adultConfirmed = false,
  }) async => _fail();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client) {
    // Lives as long as the app, like the client itself.
    _client.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.signedIn) _googleReturned();
    }, onError: (Object _) => _googleReturned(failed: true));
  }
  final SupabaseClient _client;
  final _googleFailures = StreamController<void>.broadcast();
  bool _googlePending = false;

  /// The browser came back from Google: closes the in-app browser sheet on
  /// iOS, which stays open otherwise, and reports a failed sign-in.
  void _googleReturned({bool failed = false}) {
    if (!_googlePending) return;
    _googlePending = false;
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      unawaited(closeInAppWebView().catchError((Object _) {}));
    }
    if (failed) _googleFailures.add(null);
  }

  @override
  bool get available => true;

  AuthUser? _map(User? u) =>
      u == null ? null : AuthUser(id: u.id, email: u.email);

  @override
  AuthUser? get currentUser => _map(_client.auth.currentUser);

  @override
  Stream<AuthUser?> userChanges() =>
      // Errors here (a cancelled Google sign-in, a failed token refresh)
      // don't change who is signed in; a lost session arrives as an event.
      _client.auth.onAuthStateChange
          .map((s) => _map(s.session?.user))
          .handleError((Object _) {});

  Never _rethrow(Object e) {
    if (e is AuthApiException && e.statusCode == '429') {
      throw const SignInException(AuthFailure.tooMany);
    }
    throw const SignInException(AuthFailure.generic);
  }

  @override
  Future<void> sendCode(String email, {required String locale}) async {
    try {
      await _client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
        data: {'locale': locale},
      );
    } catch (e) {
      _rethrow(e);
    }
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    try {
      await _client.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: code,
      );
    } on AuthApiException catch (e) {
      if (e.statusCode == '429') {
        throw const SignInException(AuthFailure.tooMany);
      }
      throw const SignInException(AuthFailure.invalidCode);
    } catch (e) {
      _rethrow(e);
    }
  }

  @override
  Stream<void> get googleFailures => _googleFailures.stream;

  @override
  Future<void> signInWithGoogle() async {
    _googlePending = true;
    var opened = false;
    try {
      opened = await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: authCallbackUrl,
      );
    } catch (_) {
      // Reported below, the same as a browser that did not open.
    }
    if (!opened) {
      _googlePending = false;
      throw const SignInException(AuthFailure.google);
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> deleteAccount() async {
    try {
      await _client.functions.invoke(
        'delete-account',
        body: {'confirm': 'DELETE'},
      );
    } on FunctionException catch (e) {
      final details = e.details;
      final reason = details is Map ? '${details['error']}' : 'failed';
      throw DeleteRefused(reason);
    }
    // The server already removed the user; drop the local session.
    await _client.auth.signOut();
  }

  @override
  Future<String> exportData() async =>
      const JsonEncoder.withIndent('  ')
          .convert(await _client.rpc('export_my_data'));

  Future<Map<String, dynamic>> _config() async {
    final rows = await _client.rpc('get_config') as List<dynamic>;
    return {
      for (final r in rows.cast<Map<String, dynamic>>())
        r['key'] as String: r['value'],
    };
  }

  @override
  Future<Profile> fetchProfile() async {
    final uid = _client.auth.currentUser!.id;
    final profileFuture = _client
        .from('profiles')
        .select('display_name, home_name, region_id, locale')
        .eq('id', uid)
        .single();
    final consentsFuture = _client
        .from('consents')
        .select('consent_type, version')
        .isFilter('withdrawn_at', null);
    final configFuture = _config();
    final profile = await profileFuture;
    final consents = await consentsFuture;
    final config = await configFuture;
    bool accepted(String type, String key) => consents.any(
      (c) => c['consent_type'] == type && c['version'] == config[key],
    );
    final name = profile['display_name'] as String?;
    final locale = profile['locale'] as String;
    final region = profile['region_id'] as String?;
    final home =
        profile['home_name'] as String? ??
        (region == null ? null : await _regionName(region, locale));
    return Profile(
      displayName: name,
      homeName: home,
      locale: locale,
      onboarded:
          name != null &&
          home != null &&
          accepted('terms', 'legal.terms_version') &&
          accepted('privacy', 'legal.privacy_version'),
    );
  }

  /// The name of a district saved by an earlier version of the app.
  Future<String?> _regionName(String id, String locale) async {
    final rows = await _client.rpc(
      'list_regions',
      params: {'p_locale': locale},
    ) as List<dynamic>;
    return rows
        .cast<Map<String, dynamic>>()
        .where((r) => r['id'] == id)
        .map((r) => r['name'] as String)
        .firstOrNull;
  }

  @override
  Future<bool> requiresAdultConfirmation() async =>
      (await _config())['onboarding.require_adult_confirmation'] == true;

  @override
  Future<void> saveProfile({
    required String displayName,
    required HomePlace? home,
    required String locale,
    required bool firstRun,
    bool adultConfirmed = false,
  }) async {
    try {
      if (firstRun) {
        final config = await _config();
        if (adultConfirmed) {
          // Recorded first: the backend refuses the terms without it when
          // the 18+ question is on.
          await _client.rpc(
            'record_consent',
            params: {'p_type': 'age_18', 'p_version': 'v1'},
          );
        }
        for (final (type, key) in [
          ('terms', 'legal.terms_version'),
          ('privacy', 'legal.privacy_version'),
        ]) {
          await _client.rpc(
            'record_consent',
            params: {'p_type': type, 'p_version': config[key]},
          );
        }
      }
      if (home != null) {
        await _client.rpc(
          'set_home_place',
          params: {
            'p_name': home.name,
            'p_country_code': home.countryCode,
            'p_lat': home.lat,
            'p_lng': home.lng,
          },
        );
      }
      await _client
          .from('profiles')
          .update({'display_name': displayName, 'locale': locale})
          .eq('id', _client.auth.currentUser!.id);
    } catch (e) {
      _rethrow(e);
    }
  }
}

/// The server refused to delete the account, for example for staff
/// accounts ([reason] is `staff_account`).
class DeleteRefused implements Exception {
  const DeleteRefused(this.reason);
  final String reason;
}
