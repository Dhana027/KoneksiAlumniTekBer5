import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/koneksi_app_bar.dart';
import '../../../core/widgets/bottom_navigation.dart';
import '../widgets/status_chip.dart';

class ReferralSubmissionsScreen extends StatefulWidget {
  const ReferralSubmissionsScreen({super.key});

  @override
  State<ReferralSubmissionsScreen> createState() =>
      _ReferralSubmissionsScreenState();
}

class _ReferralSubmissionsScreenState extends State<ReferralSubmissionsScreen> {
  int _tabIndex = 1; // Pengajuan Saya active
  int _filterIndex = 0;
  final List<String> _filters = [
    'Semua (4)',
    'Menunggu',
    'Ditinjau',
    'Direferensikan',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const KoneksiAppBar(),
      body: Column(
        children: [
          _buildSegmentedControl(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterChips(),
                  const SizedBox(height: 16),
                  _buildSubmissionCard(
                    'Senior Frontend Engineer',
                    'Tokopedia',
                    '2 hari lalu',
                    ReferralStatus.menunggu,
                  ),
                  const SizedBox(height: 12),
                  _buildSubmissionCard(
                    'Data Analyst',
                    'PT Nusantara Data',
                    '5 hari lalu',
                    ReferralStatus.ditinjau,
                  ),
                  const SizedBox(height: 12),
                  _buildSubmissionCard(
                    'UI/UX Designer Intern',
                    'Starlight Systems',
                    '1 minggu lalu',
                    ReferralStatus.direferensikan,
                  ),
                  const SizedBox(height: 12),
                  _buildSubmissionCard(
                    'Backend Engineer',
                    'GoTo Financial',
                    '2 minggu lalu',
                    ReferralStatus.ditolak,
                  ),
                ],
              ),
            ),
          ),
          KoneksiBottomNavigation(
            selectedIndex: 2,
            onDestinationSelected: (_) {},
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [_buildTab('Lowongan', 0), _buildTab('Pengajuan Saya', 1)],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isActive = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: GoogleFonts.workSans(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isActive = _filterIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _filterIndex = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(100),
                border: isActive ? null : Border.all(color: AppColors.border),
              ),
              child: Text(
                _filters[i],
                style: GoogleFonts.workSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubmissionCard(
    String title,
    String company,
    String time,
    ReferralStatus status,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.avatarBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.avatarBorder),
                ),
                child: const Icon(
                  Icons.business,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.workSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      company,
                      style: GoogleFonts.workSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              StatusChip(status: status),
              const Spacer(),
              Text(
                time,
                style: GoogleFonts.workSans(
                  fontSize: 11,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
