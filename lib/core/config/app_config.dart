import 'package:upflow_1/core/config/app_flavor.dart';

class AppConfig {
  const AppConfig({required this.flavor, required this.supabaseUrl, required this.supabaseAnonKey});

  final AppFlavor flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;

  static AppConfig fromEnvironment() {
    final flavor = appFlavorFromString(const String.fromEnvironment('FLAVOR', defaultValue: 'dev'));
    const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
    const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
    return AppConfig(flavor: flavor, supabaseUrl: supabaseUrl, supabaseAnonKey: supabaseAnonKey);
  }
}
