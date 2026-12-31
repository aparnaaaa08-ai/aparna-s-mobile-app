import 'package:material_ui/material_ui.dart';

import '../models/practice_metrics.dart';
import '../models/practice_session.dart';
import '../theme/app_theme.dart';

class MonthlyHeatmap extends StatefulWidget {
  const MonthlyHeatmap({super.key, required this.sessions});

  final List<PracticeSession> sessions;

  @override
  State<MonthlyHeatmap> createState() => _MonthlyHeatmapState();
}

class _MonthlyHeatmapState extends State<MonthlyHeatmap> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  Color _intensityColor(BuildContext context, int minutes) {
    if (minutes <= 0) return AppTheme.trackColorFor(context);
    if (minutes <= 15) return const Color(0xFFD6D0FA);
    if (minutes <= 30) return const Color(0xFFA799F2);
    if (minutes <= 60) return const Color(0xFF7B68E6);
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final dayMinutes = PracticeMetrics.minutesByDayInMonth(
      widget.sessions,
      _month,
    );
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cellCount = ((firstWeekday + daysInMonth + 6) ~/ 7) * 7;
    final rows = cellCount ~/ 7;
    final activeDays = dayMinutes.values.where((m) => m > 0).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.panelDecorationFor(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Monthly activity heatmap',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$activeDays/$daysInMonth days',
                style: TextStyle(
                  color: AppTheme.secondaryTextFor(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1);
                }),
                tooltip: 'Previous month',
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  MaterialLocalizations.of(context).formatMonthYear(_month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1);
                }),
                tooltip: 'Next month',
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: rows * 34.0,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cellCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
              ),
              itemBuilder: (context, index) {
                final day = index - firstWeekday + 1;
                if (day < 1 || day > daysInMonth) {
                  return const SizedBox.shrink();
                }
                final minutes = dayMinutes[day] ?? 0;
                final color = _intensityColor(context, minutes);
                final textColor = minutes > 30
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface;
                return Tooltip(
                  message:
                      '${MaterialLocalizations.of(context).formatShortDate(DateTime(_month.year, _month.month, day))}: $minutes min',
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Less',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.secondaryTextFor(context),
                ),
              ),
              const SizedBox(width: 6),
              for (final sample in [0, 10, 25, 45, 75])
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: _intensityColor(context, sample),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const SizedBox(width: 6),
              Text(
                'More',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.secondaryTextFor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
