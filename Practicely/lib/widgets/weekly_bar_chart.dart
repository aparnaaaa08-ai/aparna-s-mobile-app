import 'package:material_ui/material_ui.dart';

import '../models/practice_metrics.dart';
import '../models/practice_session.dart';
import '../theme/app_theme.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.sessions,
    this.dailyGoalMinutes,
  });

  final List<PracticeSession> sessions;
  final int? dailyGoalMinutes;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 6));
    final weekMinutes = PracticeMetrics.minutesForLastSevenDays(
      sessions,
      lastDay: today,
    );
    final maxMinutes = weekMinutes.fold<int>(
      dailyGoalMinutes ?? 30,
      (a, b) => a > b ? a : b,
    );
    final weekTotal = weekMinutes.fold<int>(0, (a, b) => a + b);
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const barColors = [
      AppColors.secondary,
      AppColors.primary,
      AppColors.accentTeal,
      AppColors.accentEmerald,
      AppColors.accentAmber,
      AppColors.accentPink,
      AppColors.primary,
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.panelDecorationFor(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weekly progress chart',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$weekTotal min',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final date = start.add(Duration(days: index));
                final minutes = weekMinutes[index];
                final ratio = maxMinutes == 0
                    ? 0.0
                    : (minutes / maxMinutes).clamp(0.0, 1.0);
                final isToday = index == 6;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        minutes > 0 ? '${minutes}m' : '',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.secondaryTextFor(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: minutes == 0 ? 0.06 : ratio.clamp(0.12, 1.0),
                            widthFactor: 0.56,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: minutes == 0
                                    ? AppTheme.trackColorFor(context)
                                    : barColors[index],
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dayLabels[date.weekday - 1],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday
                              ? AppColors.primary
                              : AppTheme.secondaryTextFor(context),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
