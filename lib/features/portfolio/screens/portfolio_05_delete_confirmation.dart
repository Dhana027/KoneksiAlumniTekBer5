import 'package:flutter/material.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';
import '../data/portfolio_repository.dart';
import '../models/portfolio.dart';

const Color _dangerColor = Color(0xFFB91C1C);
const Color _dangerBackground = Color(0xFFFEE2E2);

Future<bool> showPortfolioDeleteConfirmation({
  required BuildContext context,
  required Portfolio portfolio,
  required PortfolioRepository repository,
}) async {
  Future<void>? inFlightDelete;

  Future<void> deletePortfolio() {
    final future = repository
        .deletePortfolio(portfolio.id)
        .whenComplete(() => inFlightDelete = null);
    inFlightDelete = future;
    return future;
  }

  final isDeleted = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.surface,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => PortfolioDeleteConfirmationSheet(
      portfolioTitle: portfolio.title,
      onConfirm: deletePortfolio,
    ),
  );
  if (isDeleted == true) return true;

  final pendingDelete = inFlightDelete;
  if (pendingDelete == null) return false;

  await pendingDelete;
  return true;
}

class PortfolioDeleteConfirmationSheet extends StatefulWidget {
  final String portfolioTitle;

  final Future<void> Function() onConfirm;

  const PortfolioDeleteConfirmationSheet({
    super.key,
    required this.portfolioTitle,
    required this.onConfirm,
  });

  @override
  State<PortfolioDeleteConfirmationSheet> createState() =>
      _PortfolioDeleteConfirmationSheetState();
}

class _PortfolioDeleteConfirmationSheetState
    extends State<PortfolioDeleteConfirmationSheet> {
  bool _isDeleting = false;
  String? _errorMessage;

  Future<void> _handleDelete() async {
    if (_isDeleting) return;
    setState(() {
      _isDeleting = true;
      _errorMessage = null;
    });

    try {
      await widget.onConfirm();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PortfolioException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorMessage = 'Portofolio belum dapat dihapus. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9D1D8),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _dangerBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete_outline_rounded,
                    size: 24, color: _dangerColor),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hapus portofolio ini?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                '“${widget.portfolioTitle}” akan dihapus dari profil dan '
                'Talent Pool. Tindakan ini tidak dapat dibatalkan.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _dangerBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: _dangerColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isDeleting ? null : _handleDelete,
                style: FilledButton.styleFrom(
                  backgroundColor: _dangerColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _dangerColor,
                  disabledForegroundColor: Colors.white,
                ),
                child: _isDeleting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Hapus portofolio'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed:
                    _isDeleting ? null : () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
