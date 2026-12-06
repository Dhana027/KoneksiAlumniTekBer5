part of '../../../core/services/progress_repository.dart';

extension AccountProgressData on KoneksiRepository {
  Future<List<JsonRow>> accountLoad(String key) async {
    if (['profiles', 'profile_settings'].contains(key)) {
      accountSummary = Map<String, dynamic>.from(
        await client!.rpc('get_my_account_summary') as Map,
      );
      if (key == 'profile_settings') {
        return [Map<String, dynamic>.from(accountSummary['settings'] ?? {})];
      }
      return [
        {
          ...Map<String, dynamic>.from(accountSummary['profile'] ?? {}),
          'email': accountSummary['email'],
          '_permissions': accountSummary['permissions'],
          '_completion': accountSummary['profile_completion'],
        },
      ];
    }
    if (key == 'skills') {
      return rows(await client!.from('skills').select().order('name'));
    }
    return rows(await client!.from(key).select().eq('user_id', uid));
  }

  Future<JsonRow> accountSave(String table, JsonRow input) async {
    final row = {...input};
    if (table == 'profiles') {
      const allowed = {
        'full_name',
        'nrp',
        'department_code',
        'entry_year',
        'graduation_year',
        'phone',
        'city',
        'bio',
        'company',
        'job_title',
        'avatar_path',
        'linkedin_url',
        'portfolio_url',
        'interests',
      };
      row.removeWhere((k, v) => !allowed.contains(k));
      await AccountRepository(client!)
          .updateMyProfile(userId: uid, changes: row);
      return (await accountLoad('profiles')).single;
    }
    if (table == 'profile_settings') {
      if (row['terms_version'] != null) {
        await AccountRepository(client!).acceptTerms(row['terms_version']);
      }
      const allowed = {
        'show_in_directory',
        'show_cv',
        'allow_community_messages',
        'notify_connections',
        'notify_mentoring',
        'notify_career',
        'notify_activities',
        'notify_email',
      };
      row.removeWhere((k, v) => !allowed.contains(k));
      if (row.isNotEmpty) {
        await client!.from(table).update(row).eq('user_id', uid);
      }
      return (await accountLoad('profile_settings')).single;
    }
    if (table == 'cv_documents') {
      return Map<String, dynamic>.from(
        await client!
            .from(table)
            .upsert({'user_id': uid, ...row}, onConflict: 'user_id')
            .select()
            .single(),
      );
    }
    final id = row.remove('id');
    row.remove('user_id');
    return Map<String, dynamic>.from(
      id == null
          ? await client!
                .from(table)
                .insert({'user_id': uid, ...row})
                .select()
                .single()
          : await client!
                .from(table)
                .update(row)
                .eq('id', id)
                .eq('user_id', uid)
                .select()
                .single(),
    );
  }

  Future<String> ensureSkill(String name) async =>
      await client!.rpc('ensure_skill', params: {'p_name': name}) as String;
}
