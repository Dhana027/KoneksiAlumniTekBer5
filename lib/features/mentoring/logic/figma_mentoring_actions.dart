part of '../../../app/progress/app_view.dart';

mixin MentoringActions on FigmaActionHost {
  @override
  Future<void> submitMentoring() async {
    await run(() async {
      require(s.value('goals'), 'Isi tujuan mentoring.');
      final m = s.selected['mentor'];
      if (m == null) throw StateError('Pilih mentor terlebih dahulu.');
      require(s.value('slot_id'), 'Pilih jadwal mentoring.');
      final slot = (s.data['mentor_slots'] ?? [])
          .where((r) => r['id'] == s.value('slot_id'))
          .firstOrNull;
      if (slot == null) throw StateError('Jadwal tidak tersedia.');
      await s.repo.insert('mentoring_requests', {
        'student_id': s.repo.uid,
        'mentor_id': m['user_id'] ?? m['id'],
        'slot_id': slot['id'],
        'goals': s.value('goals'),
        'preparation': '${s.value('topic')}\n${s.value('preparation')}'.trim(),
        'availability_notes': s.value('availability_notes'),
        'proposed_start': slot['starts_at'],
        'proposed_end': slot['ends_at'],
        'status': 'pending',
      });
      s.changed('mentoring_requests');
      await s.go('MEN-03');
    });
  }

  @override
  Future<void> cancelRequest(String kind) async {
    await run(() async {
      final r = s.selected[kind];
      if (r == null) return;
      await s.repo.update(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
        r['id'],
        {'status': 'cancelled'},
      );
      r['status'] = 'cancelled';
      s.changed(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
      );
      toast('Pengajuan dibatalkan.');
    });
  }

  @override
  Future<void> mentorRegistration() async {
    if (s.me.isEmpty) await s.refresh('profiles');
    if (s.me['account_type'] != 'alumni') {
      toast('Pendaftaran mentor tersedia untuk alumni.');
      return;
    }
    if (!mounted) return;
    final headline = TextEditingController(text: roleCompany(s.me));
    final topics = TextEditingController();
    final ok = await showDialog<bool>(
      context: ui,
      builder: (context) => AlertDialog(
        title: const Text('Daftar jadi mentor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: headline,
              decoration: const InputDecoration(labelText: 'Headline'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: topics,
              decoration: const InputDecoration(
                labelText: 'Topik (pisahkan dengan koma)',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Jadwal konsultasi dapat ditambahkan setelah profil mentor tersimpan.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Daftar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await run(() async {
        require(headline.text, 'Isi headline.');
        await s.repo.save('mentor_profiles', {
          'user_id': s.repo.uid,
          'headline': headline.text,
          'description': s.me['bio'] ?? '',
          'topics': topics.text
              .split(',')
              .map((v) => v.trim())
              .where((v) => v.isNotEmpty)
              .toList(),
          'is_available': true,
        }, conflict: 'user_id');
        s.changed('mentors');
        toast('Profil mentor tersimpan.');
      });
      await createSlot();
    }
    headline.dispose();
    topics.dispose();
  }

  @override
  Future<void> createSlot() async {
    final d = await showDatePicker(
      context: ui,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(
      context: ui,
      initialTime: const TimeOfDay(hour: 19, minute: 0),
    );
    if (t == null) return;
    final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    await run(() async {
      await s.repo.insert('mentor_slots', {
        'mentor_id': s.repo.uid,
        'starts_at': start.toUtc().toIso8601String(),
        'ends_at': start
            .add(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
        'meeting_mode': 'online',
        'is_open': true,
      });
      toast('Jadwal mentoring ditambahkan.');
    });
  }
}
