import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GoalProgressCard extends StatelessWidget {
  const GoalProgressCard({
    super.key,
    required this.label,
    required this.loggedMinutes,
    required this.goalMinutes,
    this.gradientColors = const [AppColors.primary, AppColors.secondary],
  });

  final String label;
  final int loggedMinutes;
  final int? goalMinutes;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    final target = goalMinutes;
    final hasGoal = target != null && target > 0;
    final progress = hasGoal
        ? (loggedMinutes / target).clamp(0, 1).toDouble()
        : 0.0;
    final goalReached = hasGoal && loggedMinutes >= target;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panelDecorationFor(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                !hasGoal
                    ? 'Set in Profile'
                    : goalReached
                    ? 'Goal reached'
                    : '${(progress * 100).round()}%',
                style: TextStyle(
                  color: goalReached
                      ? AppColors.accentEmerald
                      : gradientColors.first,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            hasGoal
                ? '$loggedMinutes / $target minutes'
                : '$loggedMinutes minutes logged',
            style: TextStyle(
              color: AppTheme.secondaryTextFor(context),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '$label progress',
            value: hasGoal
                ? '${(progress * 100).round()} percent'
                : 'No goal set',
            child: LayoutBuilder(
              builder: (context, constraints) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Container(
                      width: constraints.maxWidth,
                      height: 9,
                      color: AppTheme.trackColorFor(context),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      width: constraints.maxWidth * progress,
                      height: 9,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: gradientColors,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
