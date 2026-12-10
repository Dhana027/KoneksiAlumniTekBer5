import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    if (_initialized) return;
    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
      // Link email tetap dapat dibuka dari browser/tab lain.
      authOptions: authOptions,
    );
    _initialized = true;
  }

  static const authOptions = FlutterAuthClientOptions(
    authFlowType: AuthFlowType.implicit,
  );

  static SupabaseClient get client => Supabase.instance.client;
}
