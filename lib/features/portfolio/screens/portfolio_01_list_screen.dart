import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../data/portfolio_repository.dart';
import '../models/portfolio.dart';
import '../widgets/portfolio_app_bar.dart';
import 'portfolio_02_detail_screen.dart';

/// PRT-01 · Portofolio saya (daftar portofolio milik pengguna).
///
/// Bottom navigation utama tidak dibuat di sini karena disediakan oleh
/// shell navigasi bersama (MainNavigationShell).
class PortfolioListScreen extends StatefulWidget {
  /// Opsional, berguna untuk pengujian. Bawaannya memakai Supabase.
  final PortfolioRepository? repository;

  /// Dipanggil saat tombol tambah ditekan (menuju PRT-03).
  /// Setelah selesai, daftar dimuat ulang otomatis.
  final Future<void> Function()? onAddTap;

  /// Dipanggil saat kartu portofolio ditekan. Jika kosong, bawaannya membuka
  /// PRT-02 (Detail portofolio). Setelah selesai, daftar dimuat ulang otomatis.
  final Future<void> Function(Portfolio portfolio)? onPortfolioTap;

  const PortfolioListScreen({
    super.key,
    this.repository,
    this.onAddTap,
    this.onPortfolioTap,
  });

  @override
  State<PortfolioListScreen> createState() => _PortfolioListScreenState();
}

class _PortfolioListScreenState extends State<PortfolioListScreen> {
  late final PortfolioRepository _repository;

  List<Portfolio> _portfolios = [];
  PortfolioFilter _selectedFilter = PortfolioFilter.all;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? PortfolioRepository();
    _loadPortfolios();
  }

  Future<void> _loadPortfolios() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final portfolios = await _repository.fetchMyPortfolios();
      if (!mounted) return;
      setState(() {
        _portfolios = portfolios;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error is PortfolioException
            ? error.message
            : 'Portofolio belum dapat dimuat.';
        _isLoading = false;
      });
    }
  }

  List<Portfolio> get _visiblePortfolios =>
      _portfolios.where(_selectedFilter.matches).toList();

  void _showNotReadyMessage(String screenName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Screen $screenName belum tersedia.')),
      );
  }

  Future<void> _handleAddTap() async {
    final onAddTap = widget.onAddTap;
    if (onAddTap == null) {
      _showNotReadyMessage('Tambah Portofolio');
      return;
    }
    await onAddTap();
    if (mounted) _loadPortfolios();
  }

  Future<void> _handlePortfolioTap(Portfolio portfolio) async {
    final onPortfolioTap = widget.onPortfolioTap;
    if (onPortfolioTap != null) {
      await onPortfolioTap(portfolio);
    } else {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => PortfolioDetailScreen(
            portfolio: portfolio,
            repository: _repository,
          ),
        ),
      );
    }
    if (mounted) _loadPortfolios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PortfolioAppBar(
        title: 'Portofolio saya',
        actions: [
          IconButton(
            onPressed: _handleAddTap,
            icon: const Icon(Icons.add_rounded, size: 28),
            color: AppColors.primary,
            tooltip: 'Tambah portofolio',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildBody()),
          if (!_isLoading && _errorMessage == null)
            _AddPortfolioBar(onTap: _handleAddTap),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return _ErrorState(message: _errorMessage!, onRetry: _loadPortfolios);
    }

    final visiblePortfolios = _visiblePortfolios;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadPortfolios,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          const Text(
            'Tampilkan hasil karyamu.',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Proyek yang kamu tambahkan tampil di profil dan Talent Pool.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          _FilterChips(
            selectedFilter: _selectedFilter,
            totalCount: _portfolios.length,
            onSelected: (filter) => setState(() => _selectedFilter = filter),
          ),
          const SizedBox(height: 16),
          if (_portfolios.isEmpty)
            const _EmptyState(
              title: 'Belum ada portofolio',
              message:
                  'Tambahkan proyek pertamamu supaya tampil di profil dan Talent Pool.',
            )
          else if (visiblePortfolios.isEmpty)
            const _EmptyState(
              title: 'Tidak ada portofolio',
              message: 'Belum ada portofolio pada kategori ini.',
            )
          else
            for (var index = 0; index < visiblePortfolios.length; index++) ...[
              _PortfolioCard(
                portfolio: visiblePortfolios[index],
                index: index,
                onTap: () => _handlePortfolioTap(visiblePortfolios[index]),
              ),
              const SizedBox(height: 16),
            ],
        ],
      ),
    );
  }
}

/// Chip filter: Semua (jumlah), Proyek, Desain.
class _FilterChips extends StatelessWidget {
  final PortfolioFilter selectedFilter;
  final int totalCount;
  final ValueChanged<PortfolioFilter> onSelected;

  const _FilterChips({
    required this.selectedFilter,
    required this.totalCount,
    required this.onSelected,
  });

  String _labelOf(PortfolioFilter filter) {
    return filter == PortfolioFilter.all
        ? '${filter.label} ($totalCount)'
        : filter.label;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in PortfolioFilter.values) ...[
            _FilterChip(
              label: _labelOf(filter),
              isSelected: filter == selectedFilter,
              onTap: () => onSelected(filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu satu portofolio: sampul, judul, kategori dan tahun, deskripsi singkat.
class _PortfolioCard extends StatelessWidget {
  final Portfolio portfolio;
  final int index;
  final VoidCallback onTap;

  const _PortfolioCard({
    required this.portfolio,
    required this.index,
    required this.onTap,
  });

  /// Ikon sampul sementara, dipilih dari kategori. Sampul foto asli
  /// (portfolio_files di bucket privat) bisa ditambahkan di tahap berikutnya.
  IconData get _coverIcon {
    final category = (portfolio.categoryLabel ?? '').toLowerCase();
    if (category.contains('web')) return Icons.language_rounded;
    if (category.contains('data')) return Icons.grid_view_rounded;
    return Icons.layers_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final category = portfolio.categoryLabel;
    final hasDescription = portfolio.description.trim().isNotEmpty;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: index.isEven
                      ? AppColors.infoBackground
                      : const Color(0xFFEDEFF0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_coverIcon, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      portfolio.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (category != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEFF0),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    '${portfolio.displayYear}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (hasDescription) ...[
                const SizedBox(height: 8),
                Text(
                  portfolio.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol "Tambah portofolio" di bagian bawah layar.
class _AddPortfolioBar extends StatelessWidget {
  final VoidCallback onTap;

  const _AddPortfolioBar({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: FilledButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah portofolio'),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyState({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.infoBackground,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.folder_open_rounded,
                size: 32, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Color(0xFFB91C1C)),
            const SizedBox(height: 16),
            const Text(
              'Portofolio belum dapat dimuat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
