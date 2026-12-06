import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../models/mentoring_request.dart';
import '../widgets/mentoring_widgets.dart';

/// MEN-03 — Konfirmasi Pengajuan Mentoring.
/// Figma node: 2481:11190.
///
/// Argument route: [MentoringConfirmationArgs] (dikirim dari MEN-02).
class Mentoring03RequestConfirmationScreen extends StatelessWidget {
  const Mentoring03RequestConfirmationScreen({super.key, this.args});

  static const String screenCode = 'MEN-03';
  static const String figmaNodeId = '2481:11190';

  final MentoringConfirmationArgs? args;

  void _goToMyRequests(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      MentoringRoutes.myRequests,
      (route) => route.settings.name == MentoringRoutes.hub || route.isFirst,
    );
  }

  void _backToHub(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MentoringRoutes.hub || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final routeArg = ModalRoute.of(context)?.settings.arguments;
    final data =
        args ?? (routeArg is MentoringConfirmationArgs ? routeArg : null);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHub(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.successLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Pengajuan Terkirim!',
                textAlign: TextAlign.center,
                style: GoogleFonts.workSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data == null
                    ? 'Pengajuan mentoringmu sudah dikirim ke mentor.'
                    : 'Pengajuan mentoringmu sudah dikirim ke '
                        '${data.mentor.fullName}. Kamu akan mendapat '
                        'notifikasi saat mentor merespons.',
                textAlign: TextAlign.center,
                style: GoogleFonts.workSans(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              if (data != null)
                MentoringSectionCard(
                  title: 'Ringkasan Pengajuan',
                  trailing: const MentoringStatusChip(
                    status: MentoringStatus.pending,
                  ),
                  child: Column(
                    children: [
                      MentoringInfoRow(
                        icon: Icons.person_outline,
                        label: 'Mentor',
                        value: '${data.mentor.fullName}\n${data.mentor.roleLine}',
                      ),
                      MentoringInfoRow(
                        icon: Icons.event_outlined,
                        label: 'Jadwal diajukan',
                        value: data.start == null
                            ? 'Didiskusikan dengan mentor'
                            : formatMentoringRange(data.start, data.end),
                      ),
                      MentoringInfoRow(
                        icon: Icons.flag_outlined,
                        label: 'Tujuan',
                        value: data.goals,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              const MentoringSectionCard(
                title: 'Langkah Selanjutnya',
                child: Column(
                  children: [
                    _StepRow(
                      number: '1',
                      text: 'Mentor meninjau pengajuanmu.',
                    ),
                    _StepRow(
                      number: '2',
                      text: 'Jika diterima, jadwal dan tautan pertemuan '
                          'akan dikonfirmasi.',
                    ),
                    _StepRow(
                      number: '3',
                      text: 'Pantau statusnya di menu Pengajuan Saya.',
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _goToMyRequests(context),
                child: const Text('Lihat Pengajuan Saya'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: () => _backToHub(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: GoogleFonts.workSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Kembali ke Mentoring Hub'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.text,
    this.isLast = false,
  });

  final String number;
  final String text;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.lightBlue2,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: GoogleFonts.workSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.workSans(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
