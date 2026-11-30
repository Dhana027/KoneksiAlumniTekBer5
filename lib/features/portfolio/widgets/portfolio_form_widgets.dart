import 'package:material_ui/material_ui.dart';

import 'package:fp_tekber_kel5/core/theme/app_colors.dart';

const Color _errorColor = Color(0xFFB91C1C);

const List<String> _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

class PortfolioFieldLabel extends StatelessWidget {
  final String text;
  final bool isRequired;

  const PortfolioFieldLabel({
    super.key,
    required this.text,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        children: [
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: _errorColor),
            ),
        ],
      ),
    );
  }
}

InputDecoration portfolioInputDecoration({
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF8A94A0), fontSize: 15),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(AppColors.primary, width: 1.5),
    errorBorder: border(_errorColor),
    focusedErrorBorder: border(_errorColor, width: 1.5),
  );
}

class PortfolioFormSection extends StatelessWidget {
  final String label;
  final bool isRequired;
  final Widget child;

  const PortfolioFormSection({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PortfolioFieldLabel(text: label, isRequired: isRequired),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class PortfolioMonthYearField extends FormField<DateTime> {
  PortfolioMonthYearField({
    super.key,
    required String dialogTitle,
    super.initialValue,
    ValueChanged<DateTime?>? onChanged,
    super.validator,
  }) : super(
          builder: (state) {
            final value = state.value;

            Future<void> pickValue() async {
              final picked = await showPortfolioMonthYearPicker(
                state.context,
                title: dialogTitle,
                initial: value,
              );
              if (picked == null) return;
              state.didChange(picked);
              onChanged?.call(picked);
            }

            return InkWell(
              onTap: pickValue,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: portfolioInputDecoration(
                  prefixIcon: const Icon(Icons.calendar_month_outlined,
                      color: AppColors.textSecondary),
                  suffixIcon: value == null
                      ? null
                      : IconButton(
                          onPressed: () {
                            state.didChange(null);
                            onChanged?.call(null);
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                          tooltip: 'Hapus tanggal',
                        ),
                ).copyWith(errorText: state.errorText),
                child: Text(
                  value == null
                      ? 'Bulan/Tahun'
                      : formatPortfolioMonthYear(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    color: value == null
                        ? const Color(0xFF8A94A0)
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          },
        );
}

String formatPortfolioMonthYear(DateTime date) {
  return '${_monthNames[date.month - 1]} ${date.year}';
}

Future<DateTime?> showPortfolioMonthYearPicker(
  BuildContext context, {
  required String title,
  DateTime? initial,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _MonthYearPickerDialog(title: title, initial: initial),
  );
}

class _MonthYearPickerDialog extends StatefulWidget {
  final String title;
  final DateTime? initial;

  const _MonthYearPickerDialog({required this.title, this.initial});

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  static const int _firstYear = 1990;

  late int _year;
  int? _month;

  @override
  void initState() {
    super.initState();
    _year = widget.initial?.year ?? DateTime.now().year;
    _month = widget.initial?.month;
  }

  @override
  Widget build(BuildContext context) {
    final lastYear = DateTime.now().year + 1;
    final years = [for (var year = lastYear; year >= _firstYear; year--) year];

    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButton<int>(
              value: _year,
              isExpanded: true,
              items: [
                for (final year in years)
                  DropdownMenuItem(value: year, child: Text('$year')),
              ],
              onChanged: (year) {
                if (year != null) setState(() => _year = year);
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var month = 1; month <= 12; month++)
                  ChoiceChip(
                    label: Text(_monthNames[month - 1]),
                    selected: _month == month,
                    onSelected: (_) => setState(() => _month = month),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: _month == null
              ? null
              : () => Navigator.of(context).pop(DateTime(_year, _month!, 1)),
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}

class PortfolioDashedBorderBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PortfolioDashedBorderBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(color: AppColors.border, radius: 14),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class PortfolioFormActionBar extends StatelessWidget {
  final String saveLabel;
  final bool isSaving;
  final VoidCallback onCancelTap;
  final VoidCallback onSaveTap;

  const PortfolioFormActionBar({
    super.key,
    required this.saveLabel,
    required this.isSaving,
    required this.onCancelTap,
    required this.onSaveTap,
  });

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
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSaving ? null : onCancelTap,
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
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isSaving ? null : onSaveTap,
                  child: isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(saveLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
