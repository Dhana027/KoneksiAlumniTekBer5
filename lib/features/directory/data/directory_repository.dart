import 'package:supabase_flutter/supabase_flutter.dart';

class DirectoryRepository {
  DirectoryRepository(this._client);
  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getVisibleMembers() async {
    final rows = await _client.from('member_directory').select();
    return rows.map((row) => Map<String, dynamic>.from(row)).toList();
  }

  Future<dynamic> searchMembers({
    String? query,
    String? accountType,
    int? entryYear,
    String? company,
    String? jobTitle,
    List<String>? skillIds,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      return await _client.rpc(
        'search_members',
        params: {
          'p_query': query,
          'p_account_type': accountType,
          'p_entry_year': entryYear,
          'p_company': company,
          'p_job_title': jobTitle,
          'p_skill_ids': skillIds,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
    } on PostgrestException catch (e) {
      if (e.code != 'PGRST202') rethrow;
      // Tetap membaca view yang menerapkan privasi anggota.
      final members = await getVisibleMembers();
      final q = query?.trim().toLowerCase() ?? '';
      return members
          .where((row) {
            if (accountType != null && row['account_type'] != accountType) {
              return false;
            }
            if (entryYear != null &&
                row['entry_year']?.toString() != entryYear.toString()) {
              return false;
            }
            if (company != null && row['company'] != company) return false;
            if (jobTitle != null && row['job_title'] != jobTitle) return false;
            final ids = (row['skill_ids'] as List? ?? [])
                .map((v) => v.toString())
                .toSet();
            if (!(skillIds ?? []).every(ids.contains)) return false;
            final text = [
              row['full_name'],
              row['company'],
              row['job_title'],
              ...(row['skills'] as List? ?? []),
            ].join(' ').toLowerCase();
            return q.isEmpty || text.contains(q);
          })
          .skip(offset)
          .take(limit)
          .toList();
    }
  }

  Future<dynamic> requestConnection(String recipientId) {
    return _client.rpc(
      'request_connection',
      params: {'p_recipient_id': recipientId},
    );
  }

  Future<dynamic> respondConnection({
    required String requestId,
    required String action,
  }) {
    return _client.rpc(
      'respond_connection',
      params: {'p_request_id': requestId, 'p_action': action},
    );
  }
}
