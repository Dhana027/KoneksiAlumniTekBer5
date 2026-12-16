part of '../../../app/progress/app_view.dart';

mixin ActivityActions on FigmaActionHost {
  @override
  Future<void> activityFilter() async {
    final locations =
        (s.data['activities'] ?? [])
            .map((r) => (r['location'] ?? '').toString().trim())
            .where((v) => v.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final result = await Navigator.push<Map<String, String>>(
      ui,
      MaterialPageRoute(
        builder: (_) => _ActivityFilterPage(
          category: s.category,
          timeRange: s.activityTimeRange,
          location: s.activityLocation,
          locations: locations,
        ),
      ),
    );
    if (result == null || !mounted) return;
    s
      ..activityTimeRange = result['timeRange'] ?? 'Semua'
      ..activityLocation = result['location'] ?? 'Semua';
    await s.chooseCategory(result['category'] ?? 'Semua');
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

class _ActivityFilterPage extends StatefulWidget {
  const _ActivityFilterPage({
    required this.category,
    required this.timeRange,
    required this.location,
    required this.locations,
  });

  final String category;
  final String timeRange;
  final String location;
  final List<String> locations;

  @override
  State<_ActivityFilterPage> createState() => _ActivityFilterPageState();
}

class _ActivityFilterPageState extends State<_ActivityFilterPage> {
  static const categories = ['Semua', 'Seminar', 'Workshop', 'Career'];
  static const timeRanges = [
    'Semua',
    'Pagi (06:00-10:59)',
    'Siang (11:00-14:59)',
    'Sore (15:00-17:59)',
    'Malam (18:00-21:59)',
  ];

  late String category = widget.category;
  late String timeRange = widget.timeRange;
  late String location = widget.location;

  Widget _section(
    String title,
    List<String> options,
    String value,
    ValueChanged<String> onPick,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        for (final option in options)
          ListTile(
            dense: true,
            title: Text(option),
            trailing: value == option
                ? const Icon(Icons.check_circle, color: Color(0xFF006481))
                : const Icon(Icons.circle_outlined, color: Color(0xFFBEC8CF)),
            onTap: () => onPick(option),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final locations = ['Semua', ...widget.locations];
    final content = ListView(
      children: [
        _section(
          'Kategori',
          categories,
          category,
          (v) => setState(() => category = v),
        ),
        const Divider(height: 1),
        _section(
          'Rentang jam',
          timeRanges,
          timeRange,
          (v) => setState(() => timeRange = v),
        ),
        const Divider(height: 1),
        _section(
          'Lokasi',
          locations,
          location,
          (v) => setState(() => location = v),
        ),
        const SizedBox(height: 24),
      ],
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Material(
              color: Colors.white,
              child: Column(
                children: [
                  SizedBox(
                    height: kToolbarHeight,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Expanded(
                          child: Text(
                            'Filter Kegiatan IKASI',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            category = 'Semua';
                            timeRange = 'Semua';
                            location = 'Semua';
                          }),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: content),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF006481),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => Navigator.pop(context, {
                        'category': category,
                        'timeRange': timeRange,
                        'location': location,
                      }),
                      child: const Text('Terapkan filter'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
