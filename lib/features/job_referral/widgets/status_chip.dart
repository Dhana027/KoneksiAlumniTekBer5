import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum ReferralStatus { menunggu, ditinjau, direferensikan, ditolak }

class StatusChip extends StatelessWidget {
  final ReferralStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = _statusConfig;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.bgColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 14, color: config.textColor),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: TextStyle(
              fontFamily: 'WorkSans',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: config.textColor,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig get _statusConfig {
    switch (status) {
      case ReferralStatus.menunggu:
        return _StatusConfig('Menunggu', Icons.hourglass_empty, AppColors.warningLight, AppColors.warning);
      case ReferralStatus.ditinjau:
        return _StatusConfig('Ditinjau', Icons.visibility_outlined, AppColors.lightBlue, AppColors.primaryDark);
      case ReferralStatus.direferensikan:
        return _StatusConfig('Direferensikan', Icons.send, AppColors.successLight, AppColors.success);
      case ReferralStatus.ditolak:
        return _StatusConfig('Ditolak', Icons.cancel_outlined, AppColors.errorLight, AppColors.error);
    }
  }
}

class _StatusConfig {
  final String label;
  final IconData icon;
  final Color bgColor;
  final Color textColor;
  _StatusConfig(this.label, this.icon, this.bgColor, this.textColor);
}
