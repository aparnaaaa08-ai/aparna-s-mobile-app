import 'package:material_ui/material_ui.dart';

import '../../models/practice_goal.dart';
import '../../models/practice_metrics.dart';
import '../../models/practice_profile.dart';
import '../../models/practice_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_panels.dart';
import '../../widgets/goal_progress_card.dart';
import '../../widgets/monthly_heatmap.dart';
import '../../widgets/weekly_bar_chart.dart';

class PracticeProgressTab extends StatelessWidget {
  const PracticeProgressTab({
    super.key,
    required this.sessions,
    required this.profile,
    required this.goals,
    required this.onOpenGoals,
  });

  final List<PracticeSession> sessions;
  final PracticeProfile? profile;
  final List<PracticeGoal> goals;
  final VoidCallback onOpenGoals;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final totalMinutes = PracticeMetrics.totalMinutes(sessions);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final monthStart = DateTime(today.year, today.month);
    final monthEnd = DateTime(today.year, today.month + 1);
    final todayMinutes = PracticeMetrics.minutesInRange(
      sessions,
      start: today,
      endExclusive: today.add(const Duration(days: 1)),
    );
    final weekMinutes = PracticeMetrics.minutesInRange(
      sessions,
      start: weekStart,
      endExclusive: weekEnd,
    );
    final monthMinutes = PracticeMetrics.minutesInRange(
      sessions,
      start: monthStart,
      endExclusive: monthEnd,
    );
    final currentStreak = PracticeMetrics.currentStreak(sessions, today: today);
    final longestStreak = PracticeMetrics.longestStreak(sessions);
    final completedGoals = goals.where((g) => g.isCompleted).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const TabTitle(title: 'Progress', subtitle: 'Analytics & consistency'),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Current streak',
                value: '$currentStreak days',
                accentColor: AppColors.accentAmber,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                icon: Icons.emoji_events_rounded,
                label: 'Longest streak',
                value: '$longestStreak days',
                accentColor: AppColors.accentPink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                icon: Icons.edit_note_rounded,
                label: 'Sessions',
                value: '${sessions.length}',
                accentColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                icon: Icons.timer_outlined,
                label: 'Total time',
                value: '${totalMinutes ~/ 60}h ${totalMinutes % 60}m',
                accentColor: AppColors.accentTeal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GoalProgressCard(
          label: 'Daily target',
          loggedMinutes: todayMinutes,
          goalMinutes: profile?.dailyGoalMinutes,
          gradientColors: const [AppColors.primary, AppColors.secondary],
        ),
        const SizedBox(height: 10),
        GoalProgressCard(
          label: 'Weekly target',
          loggedMinutes: weekMinutes,
          goalMinutes: profile?.weeklyGoalMinutes,
          gradientColors: const [AppColors.accentTeal, AppColors.accentEmerald],
        ),
        const SizedBox(height: 10),
        GoalProgressCard(
          label: 'Monthly target',
          loggedMinutes: monthMinutes,
          goalMinutes: profile?.monthlyGoalMinutes,
          gradientColors: const [AppColors.accentAmber, AppColors.accentPink],
        ),
        const SizedBox(height: 18),
        WeeklyBarChart(
          sessions: sessions,
          dailyGoalMinutes: profile?.dailyGoalMinutes,
        ),
        const SizedBox(height: 18),
        MonthlyHeatmap(sessions: sessions),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: onOpenGoals,
          icon: const Icon(Icons.flag_outlined),
          label: Text('Personal goals ($completedGoals/${goals.length} done)'),
        ),
      ],
    );
  }
}
