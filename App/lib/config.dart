/// Build-time configuration, passed with `--dart-define-from-file=config.json`
/// (see `config.example.json`).
abstract final class AppConfig {
  /// URL of the Supabase project that holds the firmware catalog.
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Public "anon" key of that project. It only allows reading the catalog.
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
