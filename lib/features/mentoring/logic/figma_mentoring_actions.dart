part of '../../../app/progress/app_view.dart';

// Perubahan 15 Des: nilai khusus `slot_id` saat mahasiswa mengusulkan waktu
// sendiri (bukan slot milik mentor). Jadwal akhirnya ditentukan alumni.
const mentoringUsulanSlot = 'usulan';

// Perubahan 15 Des: penanda catatan jadwal di deskripsi profil mentor.
const _jadwalPrefix = 'Jadwal biasanya tersedia: ';

mixin MentoringActions on FigmaActionHost {
  // Perubahan 15 Des: hanya mahasiswa yang boleh mengajukan sesi (sesuai RPC
  // request_mentoring). Alumni diarahkan ke "Daftar jadi Mentor".
  Future<bool> canRequestMentoring() async {
    if (s.repo.demo) return true;
    if (s.me['account_type'] == null) await s.refresh('profiles');
    if (s.me['account_type'] == 'alumni') {
      toast(
        'Pengajuan sesi khusus mahasiswa. Sebagai alumni, kamu bisa '
        'membuka sesi lewat "Daftar jadi Mentor".',
      );
      return false;
    }
    return true;
  }

  // Perubahan 15 Des: mahasiswa boleh memilih sendiri jadwal yang diharapkan
  // (tanggal + jam + durasi). Alumni tetap menyetujui jadwal akhirnya.
  Future<void> proposeMentoringTime() async {
    final current = DateTime.tryParse(s.value('proposed_start'))?.toLocal();
    final d = await showDatePicker(
      context: ui,
      initialDate: current ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Tanggal yang diharapkan',
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: ui,
      initialTime: current == null
          ? const TimeOfDay(hour: 19, minute: 0)
          : TimeOfDay.fromDateTime(current),
      helpText: 'Jam mulai',
    );
    if (t == null || !mounted) return;
    final minutes = await _chooseDuration();
    if (minutes == null) return;
    final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    if (!start.isAfter(DateTime.now())) {
      toast('Pilih waktu di masa depan.');
      return;
    }
    s.field('slot_id', mentoringUsulanSlot);
    s.field('proposed_start', start.toUtc().toIso8601String());
    s.field(
      'proposed_end',
      start.add(Duration(minutes: minutes)).toUtc().toIso8601String(),
    );
    s.update();
  }

  Future<int?> _chooseDuration() async {
    if (!mounted) return null;
    return showModalBottomSheet<int>(
      context: ui,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Durasi sesi',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            for (final m in const [30, 60, 90, 120])
              ListTile(
                title: Text(m < 60 ? '$m menit' : '${m ~/ 60}${m % 60 == 0 ? '' : ',5'} jam'),
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Future<void> submitMentoring() async {
    await run(() async {
      require(s.value('goals'), 'Isi tujuan mentoring.');
      final m = s.selected['mentor'];
      if (m == null) throw StateError('Pilih mentor terlebih dahulu.');
      // Perubahan 15 Des: jadwal bisa dari slot mentor ATAU usulan mahasiswa.
      final choice = s.value('slot_id');
      if (choice.isEmpty) {
        throw StateError(
          'Pilih jadwal mentor atau usulkan waktu yang kamu harapkan.',
        );
      }
      String? slotId;
      String start, end;
      if (choice == mentoringUsulanSlot) {
        start = s.value('proposed_start');
        end = s.value('proposed_end');
        final at = DateTime.tryParse(start);
        if (at == null || DateTime.tryParse(end) == null) {
          throw StateError('Pilih tanggal dan jam yang diharapkan.');
        }
        if (!at.isAfter(DateTime.now())) {
          throw StateError('Waktu yang diharapkan harus di masa depan.');
        }
      } else {
        final slot = (s.data['mentor_slots'] ?? [])
            .where((r) => r['id'] == choice)
            .firstOrNull;
        if (slot == null ||
            slot['is_open'] == false ||
            DateTime.parse(slot['starts_at']).isBefore(DateTime.now())) {
          throw StateError('Jadwal tidak tersedia. Pilih jadwal terbaru.');
        }
        slotId = slot['id'];
        start = slot['starts_at'];
        end = slot['ends_at'];
      }
      final created = await s.repo.insert('mentoring_requests', {
        'student_id': s.repo.uid,
        'mentor_id': m['user_id'] ?? m['id'],
        'slot_id': slotId,
        'goals': s.value('goals'),
        'preparation': '${s.value('topic')}\n${s.value('preparation')}'.trim(),
        'availability_notes': s.value('availability_notes'),
        'proposed_start': start,
        'proposed_end': end,
        'status': 'pending',
        if (s.value('cv_storage_path').isNotEmpty)
          'cv_storage_path': s.value('cv_storage_path'),
        if (s.value('cv_file_name').isNotEmpty)
          'cv_file_name': s.value('cv_file_name'),
      });
      s.selected['mentoring'] = created;
      s.forms.remove('MEN-02');
      s.changed('mentoring_requests');
      await s.go('MEN-03');
    });
  }

  @override
  Future<void> cancelRequest(String kind) async {
    // Perubahan 15 Des: pembatalan mentoring oleh mahasiswa wajib lewat
    // popup konfirmasi + alasan, supaya tidak batal karena salah pencet.
    String? reason;
    if (kind == 'mentoring') {
      final r = s.selected[kind];
      if (r == null || !['pending', 'accepted'].contains(r['status'])) {
        toast('Pengajuan ini tidak dapat dibatalkan.');
        return;
      }
      reason = await _cancelDialog(r, asMentor: false);
      if (reason == null) return;
    }
    await run(() async {
      final r = s.selected[kind];
      if (r == null || !['pending', 'accepted'].contains(r['status'])) {
        throw StateError('Pengajuan ini tidak dapat dibatalkan.');
      }
      await s.repo.update(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
        r['id'],
        {'status': 'cancelled', 'response_note': ?reason},
      );
      r['status'] = 'cancelled';
      // Perubahan 15 Des: simpan alasan & waktu agar langsung tampil di timeline.
      if (reason != null) {
        r['response_note'] = reason;
        r['responded_at'] = DateTime.now().toUtc().toIso8601String();
      }
      s.changed(
        kind == 'mentoring' ? 'mentoring_requests' : 'referral_requests',
      );
      toast('Pengajuan dibatalkan.');
    });
  }

  // Perubahan 15 Des: alur persetujuan dari sisi alumni (mentor).
  // Terima  -> alumni menetapkan jadwal akhir + tautan pertemuan.
  // Tolak   -> alasan opsional.
  // Atur pertemuan -> isi/ubah tautan & catatan setelah diterima.
  // Selesaikan -> hanya setelah waktu sesi berakhir (aturan RPC).
  // Batalkan sesi -> sesi yang sudah diterima, wajib konfirmasi + alasan.
  @override
  Future<void> manageMentoring(String action) async {
    final r = s.selected['mentoring'];
    if (r == null || r['mentor_id'] != s.repo.uid) return;
    final values = <String, dynamic>{};
    String done;
    switch (action) {
      // Perubahan 15 Des: mentor bisa membatalkan sesi yang sudah diterima.
      case 'Batalkan sesi':
        {
        if (!['pending', 'accepted'].contains(r['status'])) {
          toast('Sesi ini tidak dapat dibatalkan.');
          return;
        }
        final reason = await _cancelDialog(r, asMentor: true);
        if (reason == null) return;
        values.addAll({'status': 'cancelled', 'response_note': reason});
        done = 'Sesi dibatalkan. Mahasiswa menerima notifikasi beserta alasannya.';
        }
      case 'Terima':
        {
        final result = await _acceptDialog(r);
        if (result == null) return;
        values.addAll({
          'status': 'accepted',
          'confirmed_start': result.start.toUtc().toIso8601String(),
          'confirmed_end': result.end.toUtc().toIso8601String(),
          if (result.link.isNotEmpty) 'meeting_url': normalizeUrl(result.link),
          if (result.note.isNotEmpty) 'response_note': result.note,
        });
        done = 'Pengajuan diterima dan dijadwalkan.';
        }
      case 'Tolak':
        {
        final form = await _textDialog(
          title: 'Tolak pengajuan?',
          message: 'Beri alasan singkat agar mahasiswa bisa menyesuaikan.',
          fields: const ['Alasan penolakan (opsional)'],
          confirm: 'Tolak',
        );
        if (form == null) return;
        values.addAll({
          'status': 'rejected',
          if (form[0].isNotEmpty) 'response_note': form[0],
        });
        done = 'Pengajuan ditolak.';
        }
      case 'Atur pertemuan':
        {
        final form = await _textDialog(
          title: 'Informasi pertemuan',
          message:
              'Mahasiswa akan memakai tautan ini saat menekan "Gabung Sesi".',
          fields: const ['Tautan pertemuan', 'Catatan (opsional)'],
          initial: ['${r['meeting_url'] ?? ''}', '${r['meeting_notes'] ?? ''}'],
          confirm: 'Simpan',
        );
        if (form == null) return;
        if (form[0].isEmpty) {
          toast('Isi tautan pertemuan.');
          return;
        }
        values.addAll({
          'action': 'set_meeting',
          'meeting_url': normalizeUrl(form[0]),
          'meeting_notes': form[1],
          if (form[1].isNotEmpty) 'response_note': form[1],
        });
        done = 'Informasi pertemuan disimpan.';
        }
      case 'Selesaikan':
        {
        final end = DateTime.tryParse('${r['confirmed_end'] ?? ''}');
        if (end != null && end.isAfter(DateTime.now())) {
          toast(
            'Sesi baru bisa diselesaikan setelah ${date(end.toIso8601String(), time: true)}.',
          );
          return;
        }
        final form = await _textDialog(
          title: 'Tandai sesi selesai?',
          message: 'Tambahkan ringkasan atau catatan untuk mahasiswa.',
          fields: const ['Catatan sesi (opsional)'],
          confirm: 'Selesaikan',
        );
        if (form == null) return;
        values.addAll({
          'status': 'completed',
          if (form[0].isNotEmpty) 'response_note': form[0],
        });
        done = 'Sesi ditandai selesai.';
        }
      default:
        return;
    }
    await run(() async {
      await s.repo.update('mentoring_requests', r['id'], values);
      final settingMeeting = values['action'] == 'set_meeting';
      r.addAll({...values}..remove('action'));
      if (!settingMeeting) {
        r['responded_at'] = DateTime.now().toUtc().toIso8601String();
      }
      s.changed('mentoring_requests');
      await s.loadScreen();
      s.refreshSelection();
      toast(done);
    });
  }

  // Perubahan 15 Des: dialog Terima berisi jadwal akhir + tautan + pesan.
  // Jika mahasiswa memilih slot mentor, jamnya terkunci (dicek RPC).
  Future<({DateTime start, DateTime end, String link, String note})?>
  _acceptDialog(JsonRow r) async {
    if (!mounted) return null;
    final lockTime = r['slot_id'] != null;
    var start = DateTime.tryParse('${r['proposed_start'] ?? ''}')?.toLocal();
    var end = DateTime.tryParse('${r['proposed_end'] ?? ''}')?.toLocal();
    final link = TextEditingController(text: '${r['meeting_url'] ?? ''}');
    final note = TextEditingController();
    String? error;
    final ok = await showDialog<bool>(
      context: ui,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          Future<void> pickStart() async {
            final d = await showDatePicker(
              context: context,
              initialDate: start ?? DateTime.now().add(const Duration(days: 1)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (d == null || !context.mounted) return;
            final t = await showTimePicker(
              context: context,
              initialTime: start == null
                  ? const TimeOfDay(hour: 19, minute: 0)
                  : TimeOfDay.fromDateTime(start!),
            );
            if (t == null) return;
            final length = start != null && end != null
                ? end!.difference(start!)
                : const Duration(hours: 1);
            setState(() {
              start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
              end = start!.add(length);
              error = null;
            });
          }

          return AlertDialog(
            title: const Text('Terima pengajuan'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lockTime
                        ? 'Jadwal mengikuti slot yang dipilih mahasiswa.'
                        : 'Jadwal yang diharapkan mahasiswa. Ubah bila perlu, '
                              'ini menjadi jadwal akhir sesi.',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: lockTime ? null : pickStart,
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(
                      start == null
                          ? 'Pilih jadwal sesi'
                          : '${date(start!.toIso8601String(), time: true)} – '
                                '${end == null ? '' : '${end!.hour.toString().padLeft(2, '0')}:${end!.minute.toString().padLeft(2, '0')}'}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: link,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Tautan pertemuan (opsional)',
                      hintText: 'https://meet.google.com/…',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: note,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Pesan untuk mahasiswa (opsional)',
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (start == null || end == null) {
                    setState(() => error = 'Pilih jadwal sesi.');
                    return;
                  }
                  if (!start!.isAfter(DateTime.now())) {
                    setState(
                      () => error = lockTime
                          ? 'Waktu slot sudah lewat. Minta mahasiswa mengajukan ulang.'
                          : 'Jadwal harus di masa depan.',
                    );
                    return;
                  }
                  Navigator.pop(context, true);
                },
                child: const Text('Terima'),
              ),
            ],
          );
        },
      ),
    );
    final result = ok == true && start != null && end != null
        ? (start: start!, end: end!, link: link.text.trim(), note: note.text.trim())
        : null;
    link.dispose();
    note.dispose();
    return result;
  }

  // Perubahan 15 Des: dialog teks serbaguna (alasan, tautan, catatan).
  // Perubahan 15 Des: popup konfirmasi pembatalan untuk mahasiswa & mentor.
  // Menampilkan sesi yang akan dibatalkan, alasan wajib diisi (min. 5
  // karakter), dan tombol "Ya, batalkan" baru aktif setelah alasan diisi.
  // Mengembalikan alasan, atau null jika pengguna memilih "Kembali".
  Future<String?> _cancelDialog(JsonRow r, {required bool asMentor}) async {
    if (!mounted) return null;
    final other = asMentor
        ? str(r['student_name'], 'mahasiswa')
        : str(r['mentor_name'], 'mentor');
    final start = DateTime.tryParse(
      '${r['confirmed_start'] ?? r['proposed_start'] ?? ''}',
    );
    final accepted = r['status'] == 'accepted';
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: ui,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final ready = reason.text.trim().length >= 5;
          return AlertDialog(
            icon: const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xffba1a1a),
              size: 32,
            ),
            title: Text(
              asMentor ? 'Batalkan sesi mentoring?' : 'Batalkan pengajuan?',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asMentor
                        ? 'Sesi bersama $other akan dibatalkan.'
                        : 'Pengajuan mentoring ke $other akan dibatalkan.',
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (start != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${accepted ? 'Jadwal' : 'Usulan jadwal'}: '
                      '${mentoringSlotLabel(start.toLocal())}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Tindakan ini permanen, dan $other akan menerima '
                    'notifikasi beserta alasanmu.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xffba1a1a),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reason,
                    autofocus: true,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 300,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Alasan pembatalan (wajib)',
                      hintText: 'Mis. ada jadwal mendadak, mohon ajukan ulang',
                      helperText: 'Minimal 5 karakter',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Kembali'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffba1a1a),
                ),
                onPressed: ready ? () => Navigator.pop(context, true) : null,
                child: const Text('Ya, batalkan'),
              ),
            ],
          );
        },
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    return ok == true ? text : null;
  }

  Future<List<String>?> _textDialog({
    required String title,
    required String message,
    required List<String> fields,
    required String confirm,
    List<String> initial = const [],
  }) async {
    if (!mounted) return null;
    final controllers = [
      for (var i = 0; i < fields.length; i++)
        TextEditingController(text: i < initial.length ? initial[i] : ''),
    ];
    final ok = await showDialog<bool>(
      context: ui,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: const TextStyle(fontSize: 13)),
              for (var i = 0; i < fields.length; i++) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: controllers[i],
                  minLines: 1,
                  maxLines: fields[i].startsWith('Tautan') ? 1 : 3,
                  decoration: InputDecoration(labelText: fields[i]),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    final values = [for (final c in controllers) c.text.trim()];
    for (final c in controllers) {
      c.dispose();
    }
    return ok == true ? values : null;
  }

  // Perubahan 15 Des: form "Daftar jadi Mentor" untuk alumni, mirip form
  // pengajuan: ringkasan, deskripsi, bidang (jadi label di dashboard), dan
  // catatan jadwal yang biasanya tersedia. Kalau sudah terdaftar, form
  // terisi otomatis sehingga bisa diperbarui & menambah jadwal baru.
  @override
  Future<void> mentorRegistration() async {
    if (s.me['account_type'] == null) await s.refresh('profiles');
    if (!s.repo.demo && s.me['account_type'] != 'alumni') {
      toast('Pendaftaran mentor tersedia untuk alumni.');
      return;
    }
    if (!mounted) return;
    final existing = (s.data['mentors'] ?? [])
        .where((r) => (r['user_id'] ?? r['id']) == s.repo.uid)
        .firstOrNull;
    final oldDescription = str(existing?['description'], '');
    final splitAt = oldDescription.indexOf(_jadwalPrefix);
    final form = await _textDialog(
      title: existing == null ? 'Daftar jadi mentor' : 'Perbarui profil mentor',
      message:
          'Bidang tampil sebagai label di kartu mentor. Catatan jadwal '
          'membantu mahasiswa memilih waktu pengajuan.',
      fields: const [
        'Ringkasan (mis. Product Designer · Gojek)',
        'Deskripsi singkat',
        'Bidang, pisahkan koma (mis. UI/UX, Python)',
        'Catatan jadwal (mis. Sabtu–Minggu 16.00–21.00)',
      ],
      initial: [
        str(existing?['headline'], roleCompany(s.me)),
        splitAt < 0
            ? oldDescription
            : oldDescription.substring(0, splitAt).trim(),
        strings(existing?['topics']).join(', '),
        splitAt < 0
            ? ''
            : oldDescription.substring(splitAt + _jadwalPrefix.length).trim(),
      ],
      confirm: existing == null ? 'Daftar' : 'Simpan',
    );
    if (form == null) return;
    var saved = false;
    await run(() async {
      require(form[0], 'Isi ringkasan profil mentor.');
      final topics = form[2]
          .split(',')
          .map((v) => v.trim())
          .where((v) => v.isNotEmpty)
          .toList();
      if (topics.isEmpty) throw StateError('Isi minimal satu bidang.');
      await s.repo.save('mentor_profiles', {
        'user_id': s.repo.uid,
        'headline': form[0],
        'description': [
          form[1].isEmpty ? str(s.me['bio'], '') : form[1],
          if (form[3].isNotEmpty) '$_jadwalPrefix${form[3]}',
        ].where((v) => v.isNotEmpty).join('\n\n'),
        'topics': topics,
        'is_available': true,
      }, conflict: 'user_id');
      s.changed('mentors');
      await s.refresh('mentors');
      saved = true;
      toast('Profil mentor tersimpan.');
    });
    if (!saved || !mounted) return;
    final more = await _textDialog(
      title: 'Tambah jadwal konsultasi?',
      message:
          'Jadwal yang kamu buka akan muncul sebagai pilihan di form '
          'pengajuan mahasiswa. Mahasiswa juga tetap bisa mengusulkan waktu lain.',
      fields: const [],
      confirm: 'Tambah jadwal',
    );
    if (more != null) await createSlot();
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
    // Perubahan 15 Des: durasi jadwal bisa dipilih, tidak selalu 1 jam.
    final minutes = await _chooseDuration();
    if (minutes == null) return;
    final start = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    if (!start.isAfter(DateTime.now())) {
      toast('Pilih waktu di masa depan.');
      return;
    }
    var added = false;
    await run(() async {
      await s.repo.insert('mentor_slots', {
        'mentor_id': s.repo.uid,
        'starts_at': start.toUtc().toIso8601String(),
        'ends_at': start
            .add(Duration(minutes: minutes))
            .toUtc()
            .toIso8601String(),
        'meeting_mode': 'online',
        'is_open': true,
      });
      added = true;
      toast('Jadwal ${date(start.toIso8601String(), time: true)} ditambahkan.');
    });
    // Perubahan 15 Des: tawarkan menambah jadwal lagi tanpa menghapus yang lama.
    if (!added || !mounted) return;
    final again = await _textDialog(
      title: 'Tambah jadwal lain?',
      message: 'Jadwal sebelumnya tetap tersimpan.',
      fields: const [],
      confirm: 'Tambah lagi',
    );
    if (again != null) await createSlot();
  }
}
