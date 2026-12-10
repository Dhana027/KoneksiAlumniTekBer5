import 'package:flutter/foundation.dart';

class AppConfig {
  static const mode = String.fromEnvironment('APP_MODE', defaultValue: 'auto');
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const _redirect = String.fromEnvironment('AUTH_REDIRECT_URL');
  static String get redirect => _redirect.isNotEmpty
      ? _redirect
      : kIsWeb
      ? '${Uri.base.origin}/'
      : 'id.ac.its.koneksi://login-callback/';
  static const initialScreen = String.fromEnvironment(
    'INITIAL_SCREEN',
    defaultValue: 'AUTH-01',
  );
  static bool get demo => mode == 'demo' || (mode == 'auto' && key.isEmpty);
  static bool get configured =>
      Uri.tryParse(url)?.scheme == 'https' &&
      key.isNotEmpty &&
      !key.contains('ISI_');
}
