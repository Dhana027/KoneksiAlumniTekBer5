import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bottom_navigation.dart';
import '../widgets/status_chip.dart';

class ReferralStatusScreen extends StatelessWidget {
  const ReferralStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailCard(),
                    const SizedBox(height: 16),
                    _buildProgressTimeline(),
                    const SizedBox(height: 16),
                    _buildReferrerMessage(),
                  ],
                ),
              ),
            ),
            _buildActionBar(context),
            KoneksiBottomNavigation(selectedIndex: 2, onDestinationSelected: (_) {}),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, size: 22), onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 4),
          Text('Status referral', style: GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildDetailCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppColors.avatarBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.avatarBorder),
                ),
                child: const Icon(Icons.business, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('UI/UX Designer Intern', style: GoogleFonts.workSans(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text('Starlight Systems', style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const StatusChip(status: ReferralStatus.direferensikan),
          const SizedBox(height: 12),
          _infoRow('Referrer', 'Michael Chang'),
          const SizedBox(height: 8),
          _infoRow('Dokumen', 'Budi_Santoso_CV.pdf'),
          const SizedBox(height: 8),
          _infoRow('Diajukan', '18 November 2026'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label, style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textSecondary))),
        Expanded(child: Text(value, style: GoogleFonts.workSans(fontSize: 13, fontWeight: FontWeight.w500))),
      ],
    );
  }

  Widget _buildProgressTimeline() {
    final steps = [
      _TimelineStep('Pengajuan dikirim', '18 Nov 2026', true, true),
      _TimelineStep('Ditinjau referrer', '19 Nov 2026', true, true),
      _TimelineStep('Direferensikan', '20 Nov 2026', true, false),
      _TimelineStep('Proses rekrutmen', '', false, false),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Progress', style: GoogleFonts.workSans(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...List.generate(steps.length, (i) {
            final step = steps[i];
            final isLast = i == steps.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        Container(
                          width: 20, height: 20,
                          decoration: BoxDecoration(
                            color: step.completed ? AppColors.success : AppColors.background,
                            shape: BoxShape.circle,
                            border: step.completed ? null : Border.all(color: AppColors.border, width: 2),
                          ),
                          child: step.completed
                              ? const Icon(Icons.check, size: 12, color: Colors.white)
                              : (step.isCurrent
                                  ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)))
                                  : null),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(width: 2, color: step.completed ? AppColors.success : AppColors.border),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.title, style: GoogleFonts.workSans(fontSize: 13, fontWeight: FontWeight.w600)),
                          if (step.date.isNotEmpty)
                            Text(step.date, style: GoogleFonts.workSans(fontSize: 12, color: AppColors.textHint)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReferrerMessage() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('Pesan dari referrer', style: GoogleFonts.workSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"Saya sudah mereferensikan profilmu ke tim HR. Mereka akan menghubungimu dalam 1-2 minggu ke depan. Good luck!"',
            style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textPrimary, height: 1.5, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('Lihat Lowongan', style: GoogleFonts.workSans(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.chat, size: 18),
              label: Text('Kirim Pesan', style: GoogleFonts.workSans(fontWeight: FontWeight.w600)),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep {
  final String title;
  final String date;
  final bool completed;
  final bool isCurrent;
  _TimelineStep(this.title, this.date, this.completed, this.isCurrent);
}
