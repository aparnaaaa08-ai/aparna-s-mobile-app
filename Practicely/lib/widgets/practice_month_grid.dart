import 'package:material_ui/material_ui.dart';

import '../models/practice_metrics.dart';
import '../models/practice_session.dart';
import '../theme/app_theme.dart';

class PracticeMonthGrid extends StatelessWidget {
  const PracticeMonthGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.sessions,
    required this.onSelectDate,
    required this.onChangeMonth,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<PracticeSession> sessions;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<int> onChangeMonth;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final firstWeekday = DateTime(month.year, month.month, 1).weekday - 1;
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((firstWeekday + dayCount + 6) ~/ 7) * 7;
    final rowCount = cellCount ~/ 7;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      decoration: AppTheme.panelDecorationFor(context),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onChangeMonth(-1),
                tooltip: 'Previous month',
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  MaterialLocalizations.of(context).formatMonthYear(month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: () => onChangeMonth(1),
                tooltip: 'Next month',
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const Row(
            children: [
              _WeekdayLabel('M'),
              _WeekdayLabel('T'),
              _WeekdayLabel('W'),
              _WeekdayLabel('T'),
              _WeekdayLabel('F'),
              _WeekdayLabel('S'),
              _WeekdayLabel('S'),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: rowCount * 43,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cellCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 3,
                crossAxisSpacing: 2,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - firstWeekday + 1;
                if (dayNumber < 1 || dayNumber > dayCount) {
                  return const SizedBox.shrink();
                }
                final date = DateTime(month.year, month.month, dayNumber);
                final status = PracticeMetrics.statusForDate(
                  sessions,
                  date: date,
                  today: today,
                );
                final selected = PracticeMetrics.sameDay(date, selectedDate);
                final isToday = PracticeMetrics.sameDay(date, today);
                return _CalendarDayCell(
                  date: date,
                  status: status,
                  selected: selected,
                  isToday: isToday,
                  onTap: () => onSelectDate(date),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: const Color(0xFFD8DCEC)),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.status,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final PracticeDayStatus status;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completed = status == PracticeDayStatus.completed;
    final missed = status == PracticeDayStatus.missed;
    final textColor = completed
        ? Colors.white
        : missed
        ? AppColors.missedText
        : Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: completed
              ? AppColors.primary
              : missed
              ? AppColors.missedBackground
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected || isToday
                ? AppColors.secondary
                : Colors.transparent,
            width: selected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: selected || completed || missed
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Center(
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
