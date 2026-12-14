import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import '../models/portfolio.dart';
import '../models/portfolio_draft.dart';
import 'portfolio_form_widgets.dart';

String? normalizePortfolioUrl(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  if (RegExp(r'^https?://', caseSensitive: false).hasMatch(text)) return text;
  return 'https://$text';
}

String _urlForField(String? url) {
  final text = url?.trim() ?? '';
  if (text.toLowerCase().startsWith('https://')) return text.substring(8);
  return text;
}

DateTime? _firstOfMonth(DateTime? date) {
  return date == null ? null : DateTime(date.year, date.month, 1);
}

class PortfolioFormData {
  final TextEditingController titleController;
  final TextEditingController roleController;
  final TextEditingController descriptionController;
  final TextEditingController urlController;

  String? category;
  DateTime? startedOn;
  DateTime? finishedOn;

  final List<String> skills;

  PortfolioFormData({
    String title = '',
    this.category,
    this.startedOn,
    this.finishedOn,
    String role = '',
    String description = '',
    String url = '',
    this.skills = const [],
  })  : titleController = TextEditingController(text: title),
        roleController = TextEditingController(text: role),
        descriptionController = TextEditingController(text: description),
        urlController = TextEditingController(text: url);

  factory PortfolioFormData.fromPortfolio(Portfolio portfolio) {
    return PortfolioFormData(
      title: portfolio.title,
      category: portfolio.category,
      startedOn: portfolio.startedOn,
      finishedOn: portfolio.finishedOn,
      role: portfolio.projectRole ?? '',
      description: portfolio.description,
      url: _urlForField(portfolio.projectUrl),
      skills: portfolio.skillLabels,
    );
  }

  PortfolioDraft toDraft() {
    final role = roleController.text.trim();
    return PortfolioDraft(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      category: category!,
      startedOn: _firstOfMonth(startedOn),
      finishedOn: _firstOfMonth(finishedOn),
      projectRole: role.isEmpty ? null : role,
      projectUrl: normalizePortfolioUrl(urlController.text),
      skills: skills,
    );
  }

  void dispose() {
    titleController.dispose();
    roleController.dispose();
    descriptionController.dispose();
    urlController.dispose();
  }
}

class PortfolioFormFields extends StatelessWidget {
  final PortfolioFormData data;

  const PortfolioFormFields({super.key, required this.data});

  String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Judul proyek wajib diisi';
    if (text.length > 200) return 'Judul maksimal 200 karakter';
    return null;
  }

  String? _validateCategory(String? value) {
    return value == null ? 'Kategori wajib dipilih' : null;
  }

  String? _validateFinishedOn(DateTime? value) {
    final start = data.startedOn;
    if (value == null || start == null) return null;
    final isBefore = DateTime(value.year, value.month)
        .isBefore(DateTime(start.year, start.month));
    return isBefore ? 'Selesai tidak boleh sebelum mulai' : null;
  }

  String? _validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) return 'Deskripsi wajib diisi';
    return null;
  }

  String? _validateUrl(String? value) {
    final normalized = normalizePortfolioUrl(value ?? '');
    if (normalized == null) return null;
    final uri = Uri.tryParse(normalized);
    final isValid =
        uri != null && !normalized.contains(' ') && uri.host.contains('.');
    return isValid ? null : 'Masukkan tautan yang valid';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PortfolioFormSection(
          label: 'Judul proyek',
          isRequired: true,
          child: TextFormField(
            controller: data.titleController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
            validator: _validateTitle,
            decoration: portfolioInputDecoration(
              hint: 'Contoh: Redesain Aplikasi KonekSI',
            ),
          ),
        ),
        const SizedBox(height: 20),
        PortfolioFormSection(
          label: 'Kategori',
          isRequired: true,
          child: DropdownButtonFormField<String>(
            initialValue: data.category,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            hint: const Text(
              'Pilih kategori',
              style: TextStyle(color: Color(0xFF8A94A0)),
            ),
            items: [
              for (final category in PortfolioCategories.withCurrent(data.category))
                DropdownMenuItem(value: category, child: Text(category)),
            ],
            onChanged: (value) => data.category = value,
            validator: _validateCategory,
            decoration: portfolioInputDecoration(),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: PortfolioFormSection(
                label: 'Mulai',
                child: PortfolioMonthYearField(
                  dialogTitle: 'Pilih bulan mulai',
                  initialValue: data.startedOn,
                  onChanged: (value) => data.startedOn = value,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PortfolioFormSection(
                label: 'Selesai',
                child: PortfolioMonthYearField(
                  dialogTitle: 'Pilih bulan selesai',
                  initialValue: data.finishedOn,
                  onChanged: (value) => data.finishedOn = value,
                  validator: _validateFinishedOn,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        PortfolioFormSection(
          label: 'Peran',
          child: TextFormField(
            controller: data.roleController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: portfolioInputDecoration(
              hint: 'Contoh: UI/UX Designer',
            ),
          ),
        ),
        const SizedBox(height: 20),
        PortfolioFormSection(
          label: 'Deskripsi',
          isRequired: true,
          child: TextFormField(
            controller: data.descriptionController,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            minLines: 5,
            maxLines: 8,
            validator: _validateDescription,
            decoration: portfolioInputDecoration(
              hint: 'Ceritakan tujuan, proses, dan hasil proyek...',
            ),
          ),
        ),
        const SizedBox(height: 20),
        PortfolioFormSection(
          label: 'Tautan proyek (opsional)',
          child: TextFormField(
            controller: data.urlController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            validator: _validateUrl,
            decoration: portfolioInputDecoration(
              hint: 'https://',
              prefixIcon: const Icon(Icons.link_rounded,
                  color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}