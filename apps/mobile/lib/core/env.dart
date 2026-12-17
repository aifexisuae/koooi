/// Build-time settings from `--dart-define-from-file=env.json` (untracked).
/// Only the publishable key is ever compiled into the app.
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Public website base URL for share links, e.g. https://example.app.
  static const webUrl = String.fromEnvironment('WEB_URL');

  /// Mapbox public token (starts with pk.) for the 3D flyover video recap
  /// (flag trip.video). Public tokens are meant for apps; empty turns the
  /// flyover off.
  static const mapboxPublicToken = String.fromEnvironment(
    'MAPBOX_PUBLIC_TOKEN',
  );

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
}
