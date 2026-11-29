import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bottom_navigation.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key});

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
                    _buildJobHeader(),
                    const SizedBox(height: 16),
                    _buildInfoRows(),
                    const SizedBox(height: 16),
                    _buildReferrerCard(),
                    const SizedBox(height: 16),
                    _buildSection('Deskripsi',
                        'Kami mencari UI/UX Designer berpengalaman yang mampu merancang antarmuka digital yang intuitif dan menarik untuk produk SaaS kami.'),
                    const SizedBox(height: 16),
                    _buildBulletSection('Tanggung Jawab', [
                      'Merancang wireframe, mockup, dan prototipe interaktif',
                      'Melakukan user research dan usability testing',
                      'Berkolaborasi dengan tim product dan engineering',
                    ]),
                    const SizedBox(height: 16),
                    _buildBulletSection('Kualifikasi', [
                      'Minimal 3 tahun pengalaman di UI/UX Design',
                      'Menguasai Figma, Adobe XD, atau tools sejenis',
                      'Memiliki portofolio desain yang kuat',
                    ]),
                    const SizedBox(height: 16),
                    _buildBulletSection('Keuntungan', [
                      'Asuransi kesehatan',
                      'Bekerja remote / hybrid',
                      'Cuti tahunan berbayar',
                    ]),
                  ],
                ),
              ),
            ),
            _buildActionBar(),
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
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.bookmark_border, size: 22),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildJobHeader() {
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.avatarBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.avatarBorder),
                ),
                child: const Icon(Icons.business, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Row(
                children: [
                  _chip('Remote'),
                  const SizedBox(width: 6),
                  _chip('Full-time'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Senior UI/UX Designer',
              style: GoogleFonts.workSans(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('Starlight Systems',
              style: GoogleFonts.workSans(fontSize: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildInfoRows() {
    final items = [
      ('Lokasi', 'Remote (Indonesia)', Icons.location_on_outlined),
      ('Tipe', 'Full-time', Icons.work_outline),
      ('Batas lamaran', '30 November 2026', Icons.calendar_today_outlined),
      ('Diposting', '5 hari lalu', Icons.access_time),
    ];
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(item.$3, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              SizedBox(
                width: 110,
                child: Text(item.$1, style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textSecondary)),
              ),
              Expanded(
                child: Text(item.$2, style: GoogleFonts.workSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReferrerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.avatarBackground,
            child: const Icon(Icons.person, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DIREFERENSIKAN OLEH',
                    style: GoogleFonts.workSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 0.5)),
                Text('Michael Chang • Alumni 2019',
                    style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.workSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Text(body, style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
      ],
    );
  }

  Widget _buildBulletSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.workSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.textSecondary, shape: BoxShape.circle)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item, style: GoogleFonts.workSans(fontSize: 13, color: AppColors.textSecondary, height: 1.4))),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text('Ajukan Referral', style: GoogleFonts.workSans(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: AppColors.tagBg, borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: GoogleFonts.workSans(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
    );
  }
}
