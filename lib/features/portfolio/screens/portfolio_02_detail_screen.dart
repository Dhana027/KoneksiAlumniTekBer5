import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import '../data/portfolio_repository.dart';
import '../models/portfolio.dart';
import '../widgets/portfolio_app_bar.dart';
import 'portfolio_04_edit_screen.dart';
import 'portfolio_05_delete_confirmation.dart';

const Color _chipBackground = Color(0xFFBCE6F8);
const Color _chipText = Color(0xFF003B4A);
const Color _deleteColor = Color(0xFFB91C1C);

class PortfolioDetailScreen extends StatefulWidget {
  final Portfolio portfolio;

  final PortfolioRepository? repository;

  final Future<void> Function(Portfolio portfolio)? onEditTap;

  final Future<bool> Function(Portfolio portfolio)? onDeleteTap;

  const PortfolioDetailScreen({
    super.key,
    required this.portfolio,
    this.repository,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  State<PortfolioDetailScreen> createState() => _PortfolioDetailScreenState();
}

class _PortfolioDetailScreenState extends State<PortfolioDetailScreen> {
  late final PortfolioRepository _repository;

  late Portfolio _portfolio;
  List<String> _imageUrls = [];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? PortfolioRepository();
    _portfolio = widget.portfolio;
    _loadImages();
  }

  Future<void> _loadImages() async {
    try {
      final urls = await _repository.fetchPortfolioImageUrls(_portfolio.id);
      if (!mounted) return;
      setState(() => _imageUrls = urls);
    } catch (_) {
      if (!mounted) return;
      setState(() => _imageUrls = []);
    }
  }

  Future<void> _reload() async {
    try {
      final fresh = await _repository.fetchPortfolioById(_portfolio.id);
      if (!mounted) return;
      if (fresh == null) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _portfolio = fresh);
      await _loadImages();
    } on PortfolioException catch (error) {
      _showMessage(error.message);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleEditTap() async {
    final onEditTap = widget.onEditTap;
    if (onEditTap != null) {
      await onEditTap(_portfolio);
    } else {
      final isSaved = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => PortfolioEditScreen(
            portfolio: _portfolio,
            repository: _repository,
          ),
        ),
      );
      if (isSaved != true) return;
    }
    if (mounted) _reload();
  }

  Future<void> _handleDeleteTap() async {
    final onDeleteTap = widget.onDeleteTap;
    var isDeleted = false;

    if (onDeleteTap != null) {
      isDeleted = await onDeleteTap(_portfolio);
    } else {
      try {
        isDeleted = await showPortfolioDeleteConfirmation(
          context: context,
          portfolio: _portfolio,
          repository: _repository,
        );
      } on PortfolioException catch (error) {
        if (mounted) _showMessage(error.message);
        return;
      }
      if (isDeleted && mounted) _showMessage('Portofolio berhasil dihapus.');
    }

    if (isDeleted && mounted) Navigator.of(context).pop(true);
  }

  void _copyProjectUrl() {
    Clipboard.setData(ClipboardData(text: _portfolio.projectUrl ?? ''));
    _showMessage('Tautan proyek disalin.');
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = _portfolio;
    final category = portfolio.categoryLabel;
    final period = portfolio.periodLabel;
    final hasDescription = portfolio.description.trim().isNotEmpty;

    return Scaffold(
      appBar: PortfolioAppBar(
        title: 'Detail portofolio',
        actions: [
          IconButton(
            onPressed: _handleEditTap,
            icon: const Icon(Icons.edit_outlined),
            color: AppColors.primary,
            tooltip: 'Edit portofolio',
          ),
          IconButton(
            onPressed: _handleDeleteTap,
            icon: const Icon(Icons.delete_outline_rounded),
            color: _deleteColor,
            tooltip: 'Hapus portofolio',
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _reload,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _ImageGallery(imageUrls: _imageUrls),
            const SizedBox(height: 16),
            if (category != null || period != null)
              Row(
                children: [
                  if (category != null) _InfoChip(label: category),
                  if (category != null && period != null)
                    const SizedBox(width: 10),
                  if (period != null)
                    Flexible(
                      child: Text(
                        period,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            Text(
              portfolio.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            if (hasDescription) ...[
              const SizedBox(height: 8),
              Text(
                portfolio.description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 16),
            _ProjectInfoCard(portfolio: portfolio),
            if (portfolio.skillLabels.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SkillsCard(skills: portfolio.skillLabels),
            ],
            if (portfolio.displayProjectUrl != null) ...[
              const SizedBox(height: 16),
              _ProjectLinkCard(
                displayUrl: portfolio.displayProjectUrl!,
                onTap: _copyProjectUrl,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImageGallery extends StatefulWidget {
  final List<String> imageUrls;

  const _ImageGallery({required this.imageUrls});

  @override
  State<_ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<_ImageGallery> {
  int _currentIndex = 0;

  @override
  void didUpdateWidget(covariant _ImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.imageUrls.length) _currentIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final imageUrls = widget.imageUrls;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: imageUrls.isEmpty
            ? const _CoverPlaceholder()
            : Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: imageUrls.length,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemBuilder: (context, index) => Image.network(
                      imageUrls[index],
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : const _CoverPlaceholder(),
                      errorBuilder: (context, error, stackTrace) =>
                          const _CoverPlaceholder(),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F4B59),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_currentIndex + 1}/${imageUrls.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
          size: 56, color: AppColors.primary),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: _chipBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _chipText,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProjectInfoCard extends StatelessWidget {
  final Portfolio portfolio;

  const _ProjectInfoCard({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final role = portfolio.projectRole?.trim();
    final rows = <MapEntry<String, String>>[
      if (role != null && role.isNotEmpty) MapEntry('Peran', role),
      if (portfolio.statusLabel != null)
        MapEntry('Status', portfolio.statusLabel!),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    return _SectionCard(
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child:
                    Divider(height: 1, thickness: 1, color: AppColors.divider),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rows[index].key,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    rows[index].value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SkillsCard extends StatelessWidget {
  final List<String> skills;

  const _SkillsCard({required this.skills});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(
            icon: Icons.workspace_premium_outlined,
            title: 'Keahlian yang digunakan',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final skill in skills) _InfoChip(label: skill)],
          ),
        ],
      ),
    );
  }
}

class _ProjectLinkCard extends StatelessWidget {
  final String displayUrl;
  final VoidCallback onTap;

  const _ProjectLinkCard({required this.displayUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(icon: Icons.link_rounded, title: 'Tautan proyek'),
          const SizedBox(height: 12),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.open_in_new_rounded,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      displayUrl,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
