part of '../../../app/progress/app_view.dart';

mixin ActivityActions on FigmaActionHost {
  @override
  Future<void> publishActivity() async {
    await run(() async {
      for (final k in ['title', 'category', 'starts_at', 'description']) {
        require(
          s.value(k),
          'Lengkapi judul, kategori, tanggal, dan deskripsi.',
        );
      }
      final time = s.value('time').isEmpty ? '09:00' : s.value('time');
      final start = DateTime.parse('${s.value('starts_at')}T$time:00')
          .toUtc()
          .toIso8601String();
      final r = await s.repo.insert('activities', {
        'created_by': s.repo.uid,
        'title': s.value('title'),
        'category': s.value('category'),
        'starts_at': start,
        'location': s.value('location').isEmpty
            ? 'Online'
            : s.value('location'),
        'description': s.value('description'),
        'status': 'published',
      });
      await attachFiles('activity-photos', r['id']);
      if (s.value('link').isNotEmpty) {
        await s.repo.insert('activity_links', {
          'activity_id': r['id'],
          'title': 'Link terkait',
          'url': normalizeUrl(s.value('link')),
        });
      }
      pendingFiles.remove('activity-photos');
      s.changed('activities');
      await s.go('IKS-01');
      toast('Kegiatan dipublikasikan.');
    });
  }
}
