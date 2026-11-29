import 'package:supabase_flutter/supabase_flutter.dart';

class AccountRepository {
  AccountRepository(this._client);
  final SupabaseClient _client;

  Future<Map<String, dynamic>?> getMyProfile(String userId) {
    return _client.from('profiles').select().eq('id', userId).maybeSingle();
  }

  Future<void> updateMyProfile({
    required String userId,
    required Map<String, dynamic> changes,
  }) async {
    // Hanya kolom yang diizinkan grant SQL: full_name, nrp, department_code,
    // entry_year, graduation_year, phone, city, bio, company, job_title,
    // avatar_path, linkedin_url, portfolio_url, interests.
    await _client.from('profiles').update(changes).eq('id', userId);
  }

  Future<List<Map<String, dynamic>>> getEducation(String userId) async {
    final rows = await _client.from('education_history').select().eq('user_id', userId);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<List<Map<String, dynamic>>> getExperience(String userId) async {
    final rows = await _client.from('experience_history').select().eq('user_id', userId);
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<void> acceptTerms(String version) async {
    await _client.rpc('accept_terms', params: {'p_version': version});
  }

  // Password dan logout gunakan Supabase Auth; pengaturan dibaca/update pada
  // profile_settings sesuai kolom yang diizinkan RLS/grant. CV/Avatar berada
  // pada bucket privat cv/avatars, bukan URL publik.
}
