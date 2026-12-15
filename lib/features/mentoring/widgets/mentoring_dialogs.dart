import 'package:flutter/material.dart';

import '../../../app/progress/data_binding.dart' show date, str;
import '../../../core/figma/design_canvas.dart' show mentoringSlotLabel;
import '../../../core/services/progress_repository.dart' show JsonRow;

/// Widget dialog yang dipakai bersama oleh layar-layar Mentoring.
///
/// - [chooseMentoringDuration]   : MEN-01 (tambah jadwal) dan MEN-02 (usulan).
/// - [showMentoringTextDialog]   : MEN-01 (Daftar jadi Mentor) dan MEN-05.
/// - [showAcceptMentoringDialog] : MEN-05, saat mentor menekan "Terima".
/// - [showCancelMentoringDialog] : MEN-05, pembatalan oleh mahasiswa/mentor.

/// Hasil dialog "Terima": jadwal final, tautan pertemuan, dan pesan.
typedef MentoringAcceptResult = ({
  DateTime start,
  DateTime end,
  String link,
  String note,
});

/// Bottom sheet pilihan durasi sesi: 30, 60, 90, atau 120 menit.
Future<int?> chooseMentoringDuration(BuildContext context) async {
  if (!context.mounted) return null;
  return showModalBottomSheet<int>(
    context: context,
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
              title: Text(
                m < 60
                    ? '$m menit'
                    : '${m ~/ 60}${m % 60 == 0 ? '' : ',5'} jam',
              ),
              onTap: () => Navigator.pop(context, m),
            ),
        ],
      ),
    ),
  );
}

/// Dialog isian teks serbaguna (alasan tolak, info pertemuan, catatan sesi,
/// form Daftar jadi Mentor). Mengembalikan isi tiap field, atau null jika
/// pengguna menekan "Batal". Dengan [fields] kosong, dialog menjadi
/// konfirmasi ya/tidak.
Future<List<String>?> showMentoringTextDialog(
  BuildContext context, {
  required String title,
  required String message,
  required List<String> fields,
  required String confirm,
  List<String> initial = const [],
}) async {
  if (!context.mounted) return null;
  final controllers = [
    for (var i = 0; i < fields.length; i++)
      TextEditingController(text: i < initial.length ? initial[i] : ''),
  ];
  final ok = await showDialog<bool>(
    context: context,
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

/// Dialog "Terima pengajuan" untuk mentor: jadwal final, tautan pertemuan,
/// dan pesan. Jika mahasiswa memilih slot mentor, jamnya terkunci.
Future<MentoringAcceptResult?> showAcceptMentoringDialog(
  BuildContext context,
  JsonRow r,
) async {
  if (!context.mounted) return null;
  final lockTime = r['slot_id'] != null;
  var start = DateTime.tryParse('${r['proposed_start'] ?? ''}')?.toLocal();
  var end = DateTime.tryParse('${r['proposed_end'] ?? ''}')?.toLocal();
  final link = TextEditingController(text: '${r['meeting_url'] ?? ''}');
  final note = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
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
  final MentoringAcceptResult? result =
      ok == true && start != null && end != null
      ? (
          start: start!,
          end: end!,
          link: link.text.trim(),
          note: note.text.trim(),
        )
      : null;
  link.dispose();
  note.dispose();
  return result;
}

/// Popup konfirmasi pembatalan untuk mahasiswa dan mentor. Alasan wajib
/// diisi (minimal 5 karakter) dan tombol "Ya, batalkan" baru aktif setelah
/// alasan terisi. Mengembalikan alasan, atau null jika memilih "Kembali".
Future<String?> showCancelMentoringDialog(
  BuildContext context,
  JsonRow r, {
  required bool asMentor,
}) async {
  if (!context.mounted) return null;
  final other = asMentor
      ? str(r['student_name'], 'mahasiswa')
      : str(r['mentor_name'], 'mentor');
  final start = DateTime.tryParse(
    '${r['confirmed_start'] ?? r['proposed_start'] ?? ''}',
  );
  final accepted = r['status'] == 'accepted';
  final reason = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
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
