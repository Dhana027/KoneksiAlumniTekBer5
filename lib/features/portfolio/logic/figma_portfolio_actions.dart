part of '../../../app/progress/app_view.dart';

mixin PortfolioActions on FigmaActionHost {
  @override
  Future<void> savePortfolio() async {
    await run(() async {
      require(s.value('title'), 'Isi judul proyek.');
      final old = s.selected['portfolio'];
      final row = await s.repo.save('portfolios', {
        if (s.screen == 'PRT-04' && old != null) 'id': old['id'],
        'user_id': s.repo.uid,
        'title': s.value('title'),
        'description': s.value('description'),
        'project_role': s.value('project_role'),
        'project_url': s.value('project_url').isEmpty
            ? null
            : normalizeUrl(s.value('project_url')),
        'started_on': emptyNull(s.value('started_on')),
        'finished_on': emptyNull(s.value('finished_on')),
        'technologies': <String>[s.value('category')]
            .where((v) => v.isNotEmpty)
            .toList(),
        'is_published': true,
      });
      await attachFiles('portfolio-files', row['id']);
      s.selected['portfolio'] = row;
      s.changed('portfolios');
      pendingFiles.remove('portfolio-files');
      await s.go('PRT-01');
      toast('Portofolio tersimpan.');
    });
  }

  @override
  Future<void> showPortfolioMenu() async {
    if (!mounted) return;
    final choice = await showModalBottomSheet<String>(
      context: ui,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit portofolio'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus portofolio'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (choice != null) await s.go(choice == 'edit' ? 'PRT-04' : 'PRT-05');
  }
}
