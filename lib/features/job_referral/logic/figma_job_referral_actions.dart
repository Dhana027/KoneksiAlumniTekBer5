part of '../../../app/progress/app_view.dart';

mixin JobReferralActions on FigmaActionHost {
  @override
  Future<void> submitReferral() async {
    await run(() async {
      require(s.value('motivation'), 'Isi motivasi pengajuan.');
      if (!s.terms) {
        throw StateError(
          'Izinkan referrer melihat profil dan CV sebelum mengirim pengajuan.',
        );
      }
      final j = s.selected['job'];
      if (j == null) throw StateError('Pilih lowongan terlebih dahulu.');
      final cvs = s.data['cv_documents'] ?? await s.repo.load('cv_documents');
      final cv = cvs.firstOrNull;
      if (cv == null) {
        throw StateError(
          'Unggah CV melalui menu CV & dokumen terlebih dahulu.',
        );
      }
      final created = await s.repo.insert('referral_requests', {
        'job_id': j['id'],
        'student_id': s.repo.uid,
        'alumni_id': j['posted_by'],
        'motivation':
            '${s.value('motivation')}${s.value('portfolio_url').isEmpty ? '' : '\nPortofolio: ${normalizeUrl(s.value('portfolio_url'))}'}',
        'cv_file_name': cv['file_name'],
        'cv_storage_path': cv['storage_path'],
        'status': 'pending',
      });
      s.selected['referral'] = created;
      s.forms.remove('JOB-03');
      s.changed('referral_requests');
      await s.go('JOB-04');
    });
  }

  @override
  Future<void> manageReferral(String action) async {
    final r = s.selected['referral'];
    if (r == null || r['alumni_id'] != s.repo.uid) return;
    await run(() async {
      await s.repo.update('referral_requests', r['id'], {
        'status': {
          'Tinjau': 'in_review',
          'Referensikan': 'approved',
          'Tolak': 'rejected',
        }[action],
      });
      await s.loadScreen();
      s.refreshSelection();
    });
  }

  @override
  Future<void> publishJob() async {
    await run(() async {
      for (final k in ['title', 'company', 'description', 'employment_type']) {
        require(s.value(k), 'Lengkapi judul, perusahaan, tipe, dan deskripsi.');
      }
      await s.repo.insert('jobs', {
        'posted_by': s.repo.uid,
        'title': s.value('title'),
        'company': s.value('company'),
        'location': s.value('location'),
        'employment_type': s.value('employment_type'),
        'workplace': s.value('location').toLowerCase().contains('remote')
            ? 'remote'
            : s.value('location').toLowerCase().contains('hybrid')
            ? 'hybrid'
            : 'onsite',
        'description': s.value('description'),
        'responsibilities': lines(s.value('responsibilities')),
        'qualifications': lines(s.value('qualifications')),
        'benefits': lines(s.value('benefits')),
        'closes_at': s.value('closes_at').isEmpty
            ? null
            : DateTime.parse(s.value('closes_at'))
                  .add(const Duration(hours: 23, minutes: 59))
                  .toUtc()
                  .toIso8601String(),
        'status': 'published',
        'allows_referral': true,
      });
      s.forms.remove('JOB-07');
      s.changed('jobs');
      await s.go('JOB-01');
      toast('Lowongan dipublikasikan.');
    });
  }
}
