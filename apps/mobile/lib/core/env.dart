/// Build-time settings from `--dart-define-from-file=env.json` (untracked).
/// Only the publishable key is ever compiled into the app.
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  /// Sign-in is offered only when both values are present.
  static bool get authConfigured =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      supabasePublishableKey != 'replace-with-publishable-key';
}
