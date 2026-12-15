part of '../../../core/services/progress_repository.dart';

extension AccountProgressData on KoneksiRepository {
  Future<List<JsonRow>> accountLoad(String key) async {
    if (['profiles', 'profile_settings'].contains(key)) {
      accountSummary = await loadMyAccountSummary();
      if (key == 'profile_settings') {
        return [Map<String, dynamic>.from(accountSummary['settings'] ?? {})];
      }
      List<JsonRow> skills = [];
      try {
        skills = rows(
          await client!
              .from('profile_skills')
              .select('skills(name)')
              .eq('user_id', uid),
        );
      } on PostgrestException catch (e) {
        if (!['PGRST205', 'PGRST200'].contains(e.code)) rethrow;
      }
      return [
        {
          'skills': skills
              .map((r) => r['skills']?['name'])
              .whereType<String>()
              .toList(),
          ...Map<String, dynamic>.from(accountSummary['profile'] ?? {}),
          'email': accountSummary['email'],
          '_permissions': accountSummary['permissions'],
          '_completion': accountSummary['profile_completion'],
          '_email_verified': accountSummary['email_verified'],
        },
      ];
    }
    if (key == 'skills') {
      return rows(await client!.from('skills').select().order('name'));
    }
    return rows(await client!.from(key).select().eq('user_id', uid));
  }

  Future<JsonRow> loadMyAccountSummary() {
    return pendingAccountSummary ??= _fetchAccountSummary().whenComplete(() {
      pendingAccountSummary = null;
    });
  }

  Future<JsonRow> _fetchAccountSummary() async {
    if (accountSummaryAvailable) {
      try {
        var result = await client!.rpc('get_my_account_summary');
        if (result == null) {
          await client!.rpc('ensure_my_profile');
          result = await client!.rpc('get_my_account_summary');
        }
        if (result is Map) return Map<String, dynamic>.from(result);
        throw StateError('Profil akun belum tersinkron. Coba masuk kembali.');
      } on PostgrestException catch (e) {
        if (e.code != 'PGRST202') rethrow;
        accountSummaryAvailable = false;
      }
    }
    final profile = await client!
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (profile == null) {
      await client!.rpc('ensure_my_profile');
      final repaired = await client!
          .from('profiles')
          .select()
          .eq('id', uid)
          .single();
      return _directSummary(Map<String, dynamic>.from(repaired));
    }
    return _directSummary(Map<String, dynamic>.from(profile));
  }

  Future<JsonRow> _directSummary(JsonRow profile) async {
    final settings = await client!
        .from('profile_settings')
        .select()
        .eq('user_id', uid)
        .maybeSingle();
    return {
      'profile': profile,
      'settings': settings ?? {},
      'email': client!.auth.currentUser?.email,
      'email_verified': client!.auth.currentUser?.emailConfirmedAt != null,
      'permissions': {'is_admin': false, 'can_publish_activities': false},
    };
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
      if (row['full_name'] is String &&
          client!.auth.currentUser?.userMetadata?['display_name'] != null) {
        await saveDisplayNameMetadata(row['full_name']);
      }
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

  Future<bool> cvReferenced(String path) async {
    if (demo) {
      return ['referral_requests', 'mentoring_requests'].any(
        (table) =>
            (local[table] ?? []).any((r) => r['cv_storage_path'] == path),
      );
    }
    for (final table in ['referral_requests', 'mentoring_requests']) {
      final found = await client!
          .from(table)
          .select('id')
          .eq('student_id', uid)
          .eq('cv_storage_path', path)
          .limit(1);
      if (found.isNotEmpty) return true;
    }
    return false;
  }

  Future<void> saveMySkills(List<String> names) async {
    if (demo) {
      local['profiles']?.firstOrNull?['skills'] = names;
      return;
    }
    await client!.rpc('set_my_profile_skills', params: {'p_names': names});
  }

  Future<String> ensureSkill(String name) async =>
      await client!.rpc('ensure_skill', params: {'p_name': name}) as String;
}
