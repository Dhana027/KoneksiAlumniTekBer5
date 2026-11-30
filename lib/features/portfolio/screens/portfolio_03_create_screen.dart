import 'package:flutter/material.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import '../data/portfolio_image_picker.dart';
import '../data/portfolio_repository.dart';
import '../models/portfolio_draft.dart';
import '../widgets/portfolio_app_bar.dart';
import '../widgets/portfolio_form_fields.dart';
import '../widgets/portfolio_form_widgets.dart';

class PortfolioCreateScreen extends StatefulWidget {
  final PortfolioRepository? repository;

  const PortfolioCreateScreen({super.key, this.repository});

  @override
  State<PortfolioCreateScreen> createState() => _PortfolioCreateScreenState();
}

class _PortfolioCreateScreenState extends State<PortfolioCreateScreen> {
  static const int _maxImages = 3;

  final _formKey = GlobalKey<FormState>();
  final _imagePicker = PortfolioImagePicker();
  final _form = PortfolioFormData();

  late final PortfolioRepository _repository;

  final List<PortfolioImageUpload> _images = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? PortfolioRepository();
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImages() async {
    final remainingSlots = _maxImages - _images.length;
    if (remainingSlots <= 0) {
      _showMessage('Maksimal $_maxImages gambar.');
      return;
    }

    final result = await _imagePicker.pickImages(maxCount: remainingSlots);
    if (!mounted) return;

    setState(() => _images.addAll(result.images));
    if (result.problem != null) _showMessage(result.problem!);
  }

  void _removeImage(int index) => setState(() => _images.removeAt(index));

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);
    try {
      await _repository.createPortfolio(
        draft: _form.toDraft(),
        images: _images,
      );
      if (!mounted) return;
      _showMessage('Portofolio berhasil ditambahkan.');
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
      appBar: const PortfolioAppBar(title: 'Tambah portofolio'),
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
                  _ImageUploadSection(
                    images: _images,
                    maxImages: _maxImages,
                    onAddTap: _pickImages,
                    onRemoveTap: _removeImage,
                  ),
                  const SizedBox(height: 20),
                  PortfolioFormFields(data: _form),
                ],
              ),
            ),
          ),
          PortfolioFormActionBar(
            saveLabel: 'Simpan',
            isSaving: _isSaving,
            onCancelTap: () => Navigator.of(context).pop(false),
            onSaveTap: _handleSave,
          ),
        ],
      ),
    );
  }
}

class _ImageUploadSection extends StatelessWidget {
  final List<PortfolioImageUpload> images;
  final int maxImages;
  final VoidCallback onAddTap;
  final ValueChanged<int> onRemoveTap;

  const _ImageUploadSection({
    required this.images,
    required this.maxImages,
    required this.onAddTap,
    required this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    return PortfolioDashedBorderBox(
      child: images.isEmpty ? _buildEmpty() : _buildPreviews(),
    );
  }

  Widget _buildEmpty() {
    return InkWell(
      onTap: onAddTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.infoBackground,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.image_outlined,
                  size: 24, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            const Text(
              'Unggah gambar proyek',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Maks. $maxImages gambar · JPG/PNG ≤ 5 MB',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var index = 0; index < images.length; index++)
              _ImageThumbnail(
                image: images[index],
                onRemoveTap: () => onRemoveTap(index),
              ),
            if (images.length < maxImages)
              InkWell(
                onTap: onAddTap,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.infoBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_rounded,
                      size: 28, color: AppColors.primary),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '${images.length}/$maxImages gambar · JPG/PNG ≤ 5 MB',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ImageThumbnail extends StatelessWidget {
  final PortfolioImageUpload image;
  final VoidCallback onRemoveTap;

  const _ImageThumbnail({required this.image, required this.onRemoveTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(image.bytes, fit: BoxFit.cover),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: onRemoveTap,
              customBorder: const CircleBorder(),
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFF1F4B59),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
