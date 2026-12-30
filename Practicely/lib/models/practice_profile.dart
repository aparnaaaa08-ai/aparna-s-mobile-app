class PracticeProfile {
  const PracticeProfile({
    required this.name,
    required this.focus,
    required this.dailyGoalMinutes,
    this.weeklyGoalMinutes,
    this.monthlyGoalMinutes,
  });

  final String name;
  final String focus;
  final int dailyGoalMinutes;
  final int? weeklyGoalMinutes;
  final int? monthlyGoalMinutes;

  Map<String, Object?> toRow() => {
    'name': name,
    'focus': focus,
    'daily_goal_minutes': dailyGoalMinutes,
    'weekly_goal_minutes': weeklyGoalMinutes,
    'monthly_goal_minutes': monthlyGoalMinutes,
  };

  factory PracticeProfile.fromRow(Map<String, Object?> row) => PracticeProfile(
    name: row['name'] as String,
    focus: row['focus'] as String,
    dailyGoalMinutes: row['daily_goal_minutes'] as int,
    weeklyGoalMinutes: row['weekly_goal_minutes'] as int?,
    monthlyGoalMinutes: row['monthly_goal_minutes'] as int?,
  );
}
