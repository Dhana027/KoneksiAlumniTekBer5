import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class AddJobReferralScreen extends StatefulWidget {
  const AddJobReferralScreen({super.key});

  @override
  State<AddJobReferralScreen> createState() => _AddJobReferralScreenState();
}

class _AddJobReferralScreenState extends State<AddJobReferralScreen> {
  final List<bool> _benefits = [true, true, false, false];
  final List<String> _benefitLabels = [
    'Asuransi kesehatan',
    'Bekerja remote / hybrid',
    'Cuti tahunan berbayar',
    'Tunjangan peralatan kerja',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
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
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Informasi Dasar'),
                    const SizedBox(height: 16),
                    _buildTextField(label: 'Nama perusahaan', hint: 'Contoh: PT KonekSI Teknologi', isRequired: true),
                    const SizedBox(height: 16),
                    _buildTextField(label: 'Posisi / jabatan', hint: 'Contoh: Software Engineer', isRequired: true),
                    const SizedBox(height: 16),
                    _buildTextField(label: 'Lokasi kerja', hint: 'Contoh: Jakarta Selatan / Remote', isRequired: true, prefixIcon: Icons.location_on_outlined),
                    const SizedBox(height: 16),
                    _buildDropdownField(label: 'Tipe pekerjaan', hint: 'Pilih tipe pekerjaan', isRequired: true),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Detail Pekerjaan'),
                    const SizedBox(height: 16),
                    _buildTextAreaField(label: 'Deskripsi pekerjaan', hint: 'Jelaskan gambaran umum peran ini…', isRequired: true),
                    const SizedBox(height: 16),
                    _buildTextAreaField(label: 'Tanggung jawab utama', hint: 'Daftarkan tanggung jawab utama…', isRequired: true),
                    const SizedBox(height: 16),
                    _buildTextAreaField(label: 'Kualifikasi / persyaratan', hint: 'Keterampilan dan pengalaman…', isRequired: true),
                    const SizedBox(height: 20),
                    _buildSectionTitle('Keuntungan & Batas Waktu'),
                    const SizedBox(height: 12),
                    _buildBenefitsCheckboxes(),
                    const SizedBox(height: 16),
                    _buildTextField(label: 'Batas waktu lamaran', hint: 'dd/mm/yyyy', isRequired: true, prefixIcon: Icons.calendar_today_outlined),
                  ],
                ),
              ),
            ),
            _buildActionBar(context),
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
          Text('Tambah job referral', style: GoogleFonts.workSans(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bagikan peluang karier', style: GoogleFonts.workSans(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 8),
        Text('Bantu mahasiswa & alumni KonekSI menemukan pekerjaan.',
            style: GoogleFonts.workSans(fontSize: 14, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: GoogleFonts.workSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary));
  }

  Widget _buildTextField({required String label, required String hint, bool isRequired = false, IconData? prefixIcon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, isRequired: isRequired),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              if (prefixIcon != null) ...[
                Icon(prefixIcon, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.workSans(fontSize: 14, color: AppColors.textHint),
                    border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
                  ),
                  style: GoogleFonts.workSans(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({required String label, required String hint, bool isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, isRequired: isRequired),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(child: Text(hint, style: GoogleFonts.workSans(fontSize: 14, color: AppColors.textHint))),
              const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextAreaField({required String label, required String hint, bool isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, isRequired: isRequired),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: TextField(
            maxLines: 3,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.workSans(fontSize: 14, color: AppColors.textHint),
              border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
            ),
            style: GoogleFonts.workSans(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitsCheckboxes() {
    return Column(
      children: List.generate(_benefitLabels.length, (i) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => setState(() => _benefits[i] = !_benefits[i]),
            child: Row(
              children: [
                Container(
                  width: 20, height: 20,
                  decoration: BoxDecoration(
                    color: _benefits[i] ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _benefits[i] ? AppColors.primary : AppColors.border, width: 2),
                  ),
                  child: _benefits[i] ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                ),
                const SizedBox(width: 10),
                Text(_benefitLabels[i], style: GoogleFonts.workSans(fontSize: 14)),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLabel(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: label,
        style: GoogleFonts.workSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
        children: isRequired ? [const TextSpan(text: ' *', style: TextStyle(color: AppColors.error))] : null,
      ),
    );
  }

  Widget _buildActionBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text('Batal', style: GoogleFonts.workSans(fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Publish Lowongan', style: GoogleFonts.workSans(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
