import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../core/env.dart';

/// A push shown while the app is open (the system shows the others).
class PushNote {
  const PushNote({required this.title, required this.body, this.kind});
  final String title;
  final String body;
  final String? kind;
}

/// This device's side of push notifications (S13-04): permission, the FCM
/// token and incoming messages. The server decides what is sent; the app
/// only registers where to send it.
abstract class PushMessaging {
  /// 'android' or 'ios', as the server stores it.
  String get platform;

  /// Asks for permission (the system asks once and remembers) and returns
  /// this device's token, or null when refused or unavailable.
  Future<String?> enable();

  /// The current token without asking, or null.
  Future<String?> currentToken();

  /// A new token replaced the old one.
  Stream<String> get tokenRefresh;

  /// Pushes that arrive while the app is open.
  Stream<PushNote> get foreground;

  /// The member tapped a push (the app was in the background or closed).
  Stream<String?> get opened;
}

/// Firebase Cloud Messaging, configured from env.json (see [Env]).
///
/// Uses registration tokens, which the server sends to through the HTTP v1
/// API. firebase_messaging 17 marks them deprecated in favour of direct-send
/// installation ids, which need a setting in the Firebase project; move once
/// that is configured.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging._();

  /// Null when this platform has no Firebase settings or Firebase fails to
  /// start; the app then runs without push.
  static Future<FirebasePushMessaging?> create() async {
    final options = _options();
    if (options == null) return null;
    try {
      await Firebase.initializeApp(options: options);
      return FirebasePushMessaging._();
    } catch (_) {
      return null;
    }
  }

  static FirebaseOptions? _options() {
    if (Env.firebaseProjectId.isEmpty || Env.firebaseSenderId.isEmpty) {
      return null;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (Env.firebaseAndroidApiKey.isEmpty ||
            Env.firebaseAndroidAppId.isEmpty) {
          return null;
        }
        return const FirebaseOptions(
          apiKey: Env.firebaseAndroidApiKey,
          appId: Env.firebaseAndroidAppId,
          messagingSenderId: Env.firebaseSenderId,
          projectId: Env.firebaseProjectId,
        );
      case TargetPlatform.iOS:
        if (Env.firebaseIosApiKey.isEmpty || Env.firebaseIosAppId.isEmpty) {
          return null;
        }
        return const FirebaseOptions(
          apiKey: Env.firebaseIosApiKey,
          appId: Env.firebaseIosAppId,
          messagingSenderId: Env.firebaseSenderId,
          projectId: Env.firebaseProjectId,
          iosBundleId: Env.firebaseIosBundleId,
        );
      default:
        return null;
    }
  }

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  String get platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  @override
  Future<String?> enable() async {
    try {
      final settings = await _fcm.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> currentToken() async {
    try {
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<PushNote> get foreground => FirebaseMessaging.onMessage
      .where((m) => m.notification != null)
      .map(
        (m) => PushNote(
          title: m.notification?.title ?? '',
          body: m.notification?.body ?? '',
          kind: m.data['kind'] as String?,
        ),
      );

  @override
  Stream<String?> get opened {
    final controller = StreamController<String?>();
    _fcm.getInitialMessage().then((m) {
      if (m != null) controller.add(m.data['kind'] as String?);
    });
    final sub = FirebaseMessaging.onMessageOpenedApp.listen(
      (m) => controller.add(m.data['kind'] as String?),
    );
    controller.onCancel = sub.cancel;
    return controller.stream;
  }
}
