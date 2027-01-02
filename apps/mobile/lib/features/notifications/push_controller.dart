import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_providers.dart';
import '../../data/notifications_api.dart';
import '../../data/push_messaging.dart';

/// This device's push messaging; null when the build has no Firebase
/// settings (see Env), so the app runs without push.
final pushMessagingProvider = Provider<PushMessaging?>((ref) => null);

/// Unread inbox entries, for the bell. 0 signed out or without a backend.
final unreadCountProvider = FutureProvider<int>((ref) async {
  final api = ref.watch(notificationsApiProvider);
  if (api == null || ref.watch(signedInUidProvider) == null) return 0;
  try {
    return await api.unreadCount();
  } on Exception {
    return 0;
  }
});

/// Registers this device for push while a member is signed in and the
/// notifications.push flag is on (S13-04). Permission is asked the first
/// time that happens, after sign-in, never for guests. The state is the
/// latest push received while the app is open, for the app to show.
class PushController extends Notifier<PushNote?> {
  String? _token;
  final _subs = <StreamSubscription<Object?>>[];

  @override
  PushNote? build() {
    final push = ref.watch(pushMessagingProvider);
    final api = ref.watch(notificationsApiProvider);
    final uid = ref.watch(signedInUidProvider);
    final on = ref
        .watch(enabledFlagsProvider)
        .maybeWhen(
          data: (f) => f.contains('notifications.push'),
          orElse: () => false,
        );
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _subs.clear();
    });
    if (push != null && api != null && uid != null && on) {
      unawaited(_start(push, api));
    }
    return null;
  }

  Future<void> _start(PushMessaging push, NotificationsApi api) async {
    final token = await push.enable();
    if (token == null) return;
    _token = token;
    await _register(api, token, push.platform);
    _subs
      ..add(
        push.tokenRefresh.listen((t) {
          _token = t;
          _register(api, t, push.platform);
        }),
      )
      ..add(
        push.foreground.listen((note) {
          ref.invalidate(unreadCountProvider);
          state = note;
        }),
      );
  }

  Future<void> _register(
    NotificationsApi api,
    String token,
    String platform,
  ) async {
    try {
      await api.registerToken(token, platform);
    } catch (_) {
      // Retried at the next start or token refresh.
    }
  }

  /// Stops pushes to this device for the member. Call before signing out,
  /// while the session can still prove whose token it is.
  Future<void> forget() async {
    final api = ref.read(notificationsApiProvider);
    final token =
        _token ?? await ref.read(pushMessagingProvider)?.currentToken();
    _token = null;
    if (api == null || token == null) return;
    try {
      await api.unregisterToken(token);
    } catch (_) {
      // The server also moves a token to whoever signs in next.
    }
  }
}

final pushControllerProvider = NotifierProvider<PushController, PushNote?>(
  PushController.new,
);
