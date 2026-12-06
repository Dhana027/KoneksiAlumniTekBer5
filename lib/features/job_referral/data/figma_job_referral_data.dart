part of '../../../core/services/progress_repository.dart';

extension JobReferralProgressData on KoneksiRepository {
  Future<List<JsonRow>> jobLoad(String key) async => key == 'jobs'
      ? rows(
          await client!
              .from('job_directory')
              .select()
              .order('created_at', ascending: false),
        )
      : rows(
          await client!
              .from('referral_requests')
              .select('*,jobs(title,company,location)')
              .order('created_at', ascending: false),
        );
  Future<JsonRow> requestReferralRow(JsonRow row) async {
    final id = await client!.rpc(
      'request_referral',
      params: {'p_job_id': row['job_id'], 'p_motivation': row['motivation']},
    );
    return {'id': id, ...row};
  }

  Future<void> respondReferralRow(String id, JsonRow row) async {
    await client!.rpc(
      'respond_referral',
      params: {
        'p_request_id': id,
        'p_status': row['status'],
        'p_note': row['response_note'],
      },
    );
  }

  Future<JsonRow> jobSave(JsonRow input) async {
    final row = {...input};
    final id = row.remove('id');
    row.remove('posted_by');
    return Map<String, dynamic>.from(
      id == null
          ? await client!.from('jobs').insert(row).select().single()
          : await client!
                .from('jobs')
                .update(row)
                .eq('id', id)
                .select()
                .single(),
    );
  }
}
