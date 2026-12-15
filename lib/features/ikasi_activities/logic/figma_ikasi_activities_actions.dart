part of '../../../app/progress/app_view.dart';

mixin ActivityActions on FigmaActionHost {
  @override
  Future<void> activityFilter() async {
    final choice = await showModalBottomSheet<String>(
      context: ui,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Filter Kategori',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            for (final label in ['Semua', 'Seminar', 'Workshop', 'Career'])
              ListTile(
                title: Text(label),
                selected: s.category == label,
                trailing: s.category == label ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(c, label),
              ),
          ],
        ),
      ),
    );
    if (choice != null && mounted) await s.chooseCategory(choice);
  }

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
      JsonRow? r;
      try {
        r = await s.repo.insert('activities', {
          'created_by': s.repo.uid,
          'title': s.value('title'),
          'category': s.value('category'),
          'starts_at': start,
          'location': s.value('location').isEmpty
              ? 'Online'
              : s.value('location'),
          'description': s.value('description'),
          'status': 'draft',
        });
        await attachFiles('activity-photos', r['id']);
        if (s.value('link').isNotEmpty) {
          await s.repo.insert('activity_links', {
            'activity_id': r['id'],
            'title': 'Link terkait',
            'url': normalizeUrl(s.value('link')),
          });
        }
        await s.repo.save('activities', {'id': r['id'], 'status': 'published'});
      } catch (_) {
        if (r != null) {
          final photos =
              (await s.repo.load('activities'))
                      .where((a) => a['id'] == r!['id'])
                      .firstOrNull?['activity_photos']
                  as List? ??
              [];
          await s.repo.deleteFiles(
            'activity-photos',
            photos.map((p) => p['storage_path'] as String).toList(),
          );
          await s.repo.remove('activities', r['id']);
        }
        rethrow;
      }
      pendingFiles.remove('activity-photos');
      s.draftUploads.remove('activity-photos');
      s.forms.remove('IKS-03');
      s.changed('activities');
      await s.go('IKS-01');
      toast('Kegiatan dipublikasikan.');
    });
  }
}
