import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../models/mentoring_request.dart';

/// Nama route mentoring (sama dengan yang terdaftar di `app_router.dart`).
class MentoringRoutes {
  MentoringRoutes._();

  static const hub = '/mentoring/men_01';
  static const form = '/mentoring/men_02';
  static const confirmation = '/mentoring/men_03';
  static const myRequests = '/mentoring/men_04';
  static const detail = '/mentoring/men_05';
}

/// Navigasi bottom bar dari screen mentoring (index 3 = Mentoring).
void navigateFromMentoringTab(BuildContext context, int index) {
  const routes = [
    '/home_notifications/home_01',
    '/directory/dir_01',
    '/job_referral/job_01',
    MentoringRoutes.hub,
    '/ikasi_activities/iks_01',
  ];
  if (index == 3) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MentoringRoutes.hub || route.isFirst,
    );
    return;
  }
  Navigator.of(context).pushReplacementNamed(routes[index]);
}

// -----------------------------------------------------------------------------
// Format tanggal (tanpa package intl)
// -----------------------------------------------------------------------------

const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// Contoh: "Sen, 8 Des 2026".
String formatMentoringDate(DateTime date) =>
    '${_days[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]} ${date.year}';

/// Contoh: "14.00".
String formatMentoringTime(DateTime date) =>
    '${_two(date.hour)}.${_two(date.minute)}';

/// Contoh: "Sen, 8 Des 2026 • 14.00–15.00 WIB".
String formatMentoringRange(DateTime? start, DateTime? end) {
  if (start == null) return 'Belum dijadwalkan';
  final sameDay =
      end != null &&
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
  if (end == null) {
    return '${formatMentoringDate(start)} • ${formatMentoringTime(start)}';
  }
  if (sameDay) {
    return '${formatMentoringDate(start)} • '
        '${formatMentoringTime(start)}–${formatMentoringTime(end)} WIB';
  }
  return '${formatMentoringDate(start)} ${formatMentoringTime(start)} – '
      '${formatMentoringDate(end)} ${formatMentoringTime(end)}';
}

/// Contoh: "3 hari lalu".
String formatRelative(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
  if (diff.inDays < 1) return '${diff.inHours} jam lalu';
  if (diff.inDays < 7) return '${diff.inDays} hari lalu';
  return formatMentoringDate(date);
}

/// Pilih tanggal lalu jam. Null jika dibatalkan.
Future<DateTime?> pickMentoringDateTime(
  BuildContext context, {
  DateTime? initial,
}) async {
  final now = DateTime.now();
  final base = initial ?? now.add(const Duration(days: 1));
  final date = await showDatePicker(
    context: context,
    initialDate: base.isBefore(now) ? now : base,
    firstDate: DateTime(now.year, now.month, now.day),
    lastDate: now.add(const Duration(days: 365)),
    helpText: 'Pilih tanggal',
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(base),
    helpText: 'Pilih jam',
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

// -----------------------------------------------------------------------------
// Widget
// -----------------------------------------------------------------------------

class MentoringStatusChip extends StatelessWidget {
  const MentoringStatusChip({required this.status, super.key});

  final MentoringStatus status;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg) = switch (status) {
      MentoringStatus.pending => (
        Icons.hourglass_empty,
        AppColors.warningLight,
        AppColors.warning,
      ),
      MentoringStatus.accepted => (
        Icons.event_available,
        AppColors.lightBlue,
        AppColors.primaryDark,
      ),
      MentoringStatus.completed => (
        Icons.check_circle_outline,
        AppColors.successLight,
        AppColors.success,
      ),
      MentoringStatus.rejected => (
        Icons.cancel_outlined,
        AppColors.errorLight,
        AppColors.error,
      ),
      MentoringStatus.cancelled => (
        Icons.block,
        AppColors.tagBg,
        AppColors.textSecondary,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: GoogleFonts.workSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class MentorAvatar extends StatelessWidget {
  const MentorAvatar({required this.initials, this.size = 48, super.key});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.avatarBackground,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.avatarBorder),
      ),
      child: Text(
        initials,
        style: GoogleFonts.workSans(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class TopicChip extends StatelessWidget {
  const TopicChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lightBlue2,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.workSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Kartu putih dengan judul section, dipakai di form, konfirmasi, dan detail.
class MentoringSectionCard extends StatelessWidget {
  const MentoringSectionCard({
    required this.child,
    this.title,
    this.trailing,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: GoogleFonts.workSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Baris ikon + label + nilai, untuk ringkasan.
class MentoringInfoRow extends StatelessWidget {
  const MentoringInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.workSans(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.workSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul halaman dengan tombol kembali, gaya sub-halaman.
class MentoringSubAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const MentoringSubAppBar({required this.title, super.key});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      foregroundColor: AppColors.primary,
      elevation: 0,
      shape: const Border(bottom: BorderSide(color: AppColors.divider)),
      title: Text(
        title,
        style: GoogleFonts.workSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

InputDecoration mentoringInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.workSans(fontSize: 14, color: AppColors.textHint),
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );
}

/// Pesan tengah layar untuk state kosong/error.
class MentoringMessage extends StatelessWidget {
  const MentoringMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: AppColors.textHint),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.workSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.workSans(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
