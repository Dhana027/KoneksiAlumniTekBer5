import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RequestTimeline extends StatelessWidget {
  final Map<String, dynamic> request;
  const RequestTimeline({super.key, required this.request});
  @override
  Widget build(BuildContext context) {
    final status = request['status'];
    final stopped = ['cancelled', 'rejected'].contains(status);
    final accepted = ['accepted', 'completed'].contains(status);
    final now = DateTime.now();
    final start = DateTime.tryParse(request['confirmed_start'] ?? '');
    final end = DateTime.tryParse(request['confirmed_end'] ?? '');
    final running = accepted && start != null && !now.isBefore(start);
    final steps = <({String label, dynamic time, bool done})>[
      (label: 'Pengajuan dikirim', time: request['created_at'], done: true),
      if (stopped)
        (
          label: status == 'cancelled' ? 'Dibatalkan' : 'Ditolak',
          time: request['responded_at'],
          done: true,
        )
      else ...[
        (
          label: 'Ditinjau mentor',
          time: request['responded_at'],
          done: accepted,
        ),
        (
          label: 'Diterima & dijadwalkan',
          time: accepted ? request['responded_at'] : null,
          done: accepted,
        ),
        (
          label: 'Sesi berlangsung',
          time: running ? request['confirmed_start'] : null,
          done: running,
        ),
        (
          label: 'Sesi selesai',
          time: status == 'completed'
              ? (request['responded_at'] ?? end?.toIso8601String())
              : null,
          done: status == 'completed',
        ),
      ],
    ];
    String stamp(dynamic value) {
      final date = DateTime.tryParse(value?.toString() ?? '');
      return date == null
          ? '—'
          : DateFormat('d MMM y · HH:mm', 'id_ID').format(date.toLocal());
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xffe1e3e4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history, size: 18, color: Color(0xff006481)),
              SizedBox(width: 8),
              Text(
                'Status pengajuan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final step in steps)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    step.done
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: step.done
                        ? const Color(0xff006481)
                        : const Color(0xffbec8cf),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: step.done
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        Text(
                          stamp(step.time),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xff6e797f),
                          ),
                        ),
                        // Perubahan 15 Des: tampilkan alasan pembatalan/
                        // penolakan di bawah langkah "Dibatalkan"/"Ditolak".
                        if (stopped &&
                            step.label != 'Pengajuan dikirim' &&
                            '${request['response_note'] ?? ''}'.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'Alasan: ${'${request['response_note']}'.trim()}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xffba1a1a),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
