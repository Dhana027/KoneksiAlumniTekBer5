import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fp_tekber_kel5/core/services/progress_repository.dart';

export 'dart:convert';
export 'dart:typed_data';

export 'package:http/http.dart' show Request, Response;
export 'package:flutter_test/flutter_test.dart';
export 'package:fp_tekber_kel5/core/services/progress_repository.dart';

const selfId = '00000000-0000-4000-8000-000000000001';
const otherId = '00000000-0000-4000-8000-000000000002';
const resourceId = '00000000-0000-4000-8000-000000000003';
http.Response reply(dynamic value, {int status = 200}) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json'},
);
Map<String, dynamic> body(http.Request request) =>
    Map<String, dynamic>.from(jsonDecode(request.body) as Map);

/// Contract tests run against a strict local HTTP mock, never production.
class ApiHarness {
  final requests = <http.Request>[];
  late final SupabaseClient client;
  late final KoneksiRepository repo;
  ApiHarness(
    http.Response Function(http.Request) handler, {
    AuthFlowType authFlowType = AuthFlowType.pkce,
  }) {
    client = SupabaseClient(
      'https://contract-test.supabase.co',
      'test-public-key',
      authOptions: AuthClientOptions(
        authFlowType: authFlowType,
        autoRefreshToken: false,
        pkceAsyncStorage: MemoryAuthStorage(),
      ),
      httpClient: MockClient((request) async {
        requests.add(request);
        final response = handler(request);
        return http.Response.bytes(
          response.bodyBytes,
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }),
    );
    repo = KoneksiRepository(client: client, local: {});
  }
  Future<void> login({
    Map<String, dynamic> metadata = const {},
    bool confirmed = false,
  }) => client.auth.setInitialSession(
    jsonEncode({
      'access_token': 'test-token',
      'refresh_token': 'test-refresh',
      'token_type': 'bearer',
      'expires_in': 3600,
      'user': {
        'id': selfId,
        'aud': 'authenticated',
        'email': 'test@example.com',
        'created_at': '2026-01-01T00:00:00Z',
        'app_metadata': {},
        'user_metadata': metadata,
        if (confirmed) 'email_confirmed_at': '2026-01-01T00:00:00Z',
      },
    }),
  );
  Future<void> close() => client.dispose();
}

class MemoryAuthStorage extends GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }
}
