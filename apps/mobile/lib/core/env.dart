/// Build-time settings from `--dart-define-from-file=env.json` (untracked).
/// Only the publishable key is ever compiled into the app.
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Public website base URL for the legal pages, e.g. https://example.app.
  static const webUrl = String.fromEnvironment('WEB_URL');

  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  /// Phase 1 prototype: screens use bundled sample data and save drafts on
  /// the device only. Build with --dart-define=PROTOTYPE=false once real
  /// modules replace the sample data (feature flag, doc 02).
  static const prototypeMode = bool.fromEnvironment(
    'PROTOTYPE',
    defaultValue: true,
  );

  /// Sign-in is offered only when both values are present.
  static bool get authConfigured =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      supabasePublishableKey != 'replace-with-publishable-key';

  /// Push notifications (S13-04). Firebase settings come from env.json like
  /// the rest, so no google-services.json or GoogleService-Info.plist is kept
  /// in the repository. All are public client identifiers (doc 02); the
  /// sending key stays on the server. Push is offered only when the values
  /// for this platform are present and the notifications.push flag is on.
  static const firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const firebaseSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const firebaseAndroidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const firebaseAndroidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const firebaseIosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
  );
  static const firebaseIosAppId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  static const firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );
}
