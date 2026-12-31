import 'package:material_ui/material_ui.dart';

import '../../models/practice_goal.dart';
import '../../models/practice_metrics.dart';
import '../../models/practice_profile.dart';
import '../../models/practice_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_panels.dart';
import '../../widgets/goal_progress_card.dart';
import '../../widgets/practice_session_tile.dart';
import '../../widgets/practicely_logo.dart';

class DashboardHomeTab extends StatelessWidget {
  const DashboardHomeTab({
    super.key,
    required this.profile,
    required this.sessions,
    required this.goals,
    required this.loading,
    required this.onAdd,
    required this.onShowPractice,
    required this.onOpenGoals,
    required this.onOpenSkills,
  });

  final PracticeProfile? profile;
  final List<PracticeSession> sessions;
  final List<PracticeGoal> goals;
  final bool loading;
  final VoidCallback onAdd;
  final VoidCallback onShowPractice;
  final VoidCallback onOpenGoals;
  final VoidCallback onOpenSkills;

  @override
  Widget build(BuildContext context) {
    final todayNow = DateTime.now();
    final today = DateTime(todayNow.year, todayNow.month, todayNow.day);
    final todayMinutes = PracticeMetrics.minutesOnDate(sessions, today);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final weekMinutes = PracticeMetrics.minutesInRange(
      sessions,
      start: weekStart,
      endExclusive: weekStart.add(const Duration(days: 7)),
    );
    final todaySessionCount = PracticeMetrics.sessionCountOnDate(
      sessions,
      today,
    );
    final currentStreak = PracticeMetrics.currentStreak(sessions, today: today);
    final longestStreak = PracticeMetrics.longestStreak(sessions);
    final completedGoals = goals.where((g) => g.isCompleted).length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      children: [
        Row(
          children: [
            const BrandMark(),
            const SizedBox(width: 11),
            const Text(
              'Practicely',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (profile != null)
              Text(
                'Hi, ${profile!.name.split(' ').first}',
                style: TextStyle(
                  color: AppTheme.secondaryTextFor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: AppTheme.brandGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR PRACTICE',
                style: TextStyle(
                  color: Color(0xFFDCD9FF),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                profile?.focus ?? 'Practice dashboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFFD18B),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$currentStreak day${currentStreak == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'streak',
                    style: TextStyle(color: Color(0xFFE2E5FF), fontSize: 13),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFFFFD18B),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Best: $longestStreak d',
                    style: const TextStyle(
                      color: Color(0xFFE2E5FF),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onOpenGoals,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppTheme.goalsGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.flag_rounded, color: Colors.white),
                      const SizedBox(height: 8),
                      Text(
                        '$completedGoals / ${goals.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Goals completed',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: onOpenSkills,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppTheme.streakGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                      const SizedBox(height: 8),
                      Text(
                        '$todaySessionCount today',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Manage skills',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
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
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent sessions',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(onPressed: onShowPractice, child: const Text('See all')),
          ],
        ),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (sessions.isEmpty)
          const EmptyPanel(
            title: 'No sessions yet',
            detail: 'Start your practice history with a session.',
          )
        else
          ...sessions
              .take(3)
              .map((session) => PracticeSessionTile(session: session)),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add session'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ],
    );
  }
}
