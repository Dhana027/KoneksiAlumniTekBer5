import 'package:flutter/material.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import '../data/portfolio_image_picker.dart';
import '../data/portfolio_repository.dart';
import '../models/portfolio.dart';
import '../models/portfolio_draft.dart';
import '../widgets/portfolio_app_bar.dart';
import '../widgets/portfolio_form_fields.dart';
import '../widgets/portfolio_form_widgets.dart';

class PortfolioEditScreen extends StatefulWidget {
  final Portfolio portfolio;

  final PortfolioRepository? repository;

  const PortfolioEditScreen({
    super.key,
    required this.portfolio,
    this.repository,
  });

  @override
  State<PortfolioEditScreen> createState() => _PortfolioEditScreenState();
}

class _PortfolioEditScreenState extends State<PortfolioEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = PortfolioImagePicker();

  late final PortfolioRepository _repository;
  late final PortfolioFormData _form;

  String? _currentCoverUrl;
  PortfolioImageUpload? _newCover;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? PortfolioRepository();
    _form = PortfolioFormData.fromPortfolio(widget.portfolio);
    _loadCurrentCover();
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentCover() async {
    try {
      final urls =
          await _repository.fetchPortfolioImageUrls(widget.portfolio.id);
      if (!mounted) return;
      setState(() => _currentCoverUrl = urls.isEmpty ? null : urls.first);
    } catch (_) {
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickCover() async {
    final result = await _imagePicker.pickImages(maxCount: 1);
    if (!mounted) return;

    if (result.images.isNotEmpty) {
      setState(() => _newCover = result.images.first);
    }
    if (result.problem != null) _showMessage(result.problem!);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);
    try {
      await _repository.updatePortfolio(
        portfolioId: widget.portfolio.id,
        draft: _form.toDraft(),
        newCover: _newCover,
      );
      if (!mounted) return;
      _showMessage('Perubahan berhasil disimpan.');
      Navigator.of(context).pop(true);
    } on PortfolioException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PortfolioAppBar(title: 'Edit portofolio'),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                children: [
                  _CoverEditSection(
                    newCover: _newCover,
                    currentCoverUrl: _currentCoverUrl,
                    isEnabled: !_isSaving,
                    onChangeTap: _pickCover,
                  ),
                  const SizedBox(height: 20),
                  PortfolioFormFields(data: _form),
                ],
              ),
            ),
          ),
          PortfolioFormActionBar(
            saveLabel: 'Simpan perubahan',
            isSaving: _isSaving,
            onCancelTap: () => Navigator.of(context).pop(false),
            onSaveTap: _handleSave,
          ),
        ],
      ),
    );
  }
}

class _CoverEditSection extends StatelessWidget {
  final PortfolioImageUpload? newCover;
  final String? currentCoverUrl;
  final bool isEnabled;
  final VoidCallback onChangeTap;

  const _CoverEditSection({
    required this.newCover,
    required this.currentCoverUrl,
    required this.isEnabled,
    required this.onChangeTap,
  });

  Widget _buildPreview() {
    const placeholder = _CoverPlaceholder();

    final pickedCover = newCover;
    if (pickedCover != null) {
      return Image.memory(pickedCover.bytes, fit: BoxFit.cover);
    }

    final url = currentCoverUrl;
    if (url != null) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    return placeholder;
  }

  @override
  Widget build(BuildContext context) {
    return PortfolioDashedBorderBox(
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 96,
              width: double.infinity,
              child: _buildPreview(),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: isEnabled ? onChangeTap : null,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'Ganti gambar sampul',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.infoBackground,
      alignment: Alignment.center,
      child: const Icon(Icons.layers_outlined,
          size: 40, color: AppColors.primary),
    );
  }
}
