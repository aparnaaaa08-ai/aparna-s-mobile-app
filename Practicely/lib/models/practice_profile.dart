class PracticeProfile {
  const PracticeProfile({
    required this.name,
    required this.focus,
    required this.dailyGoalMinutes,
  });

  final String name;
  final String focus;
  final int dailyGoalMinutes;

  Map<String, Object?> toRow() => {
        'name': name,
        'focus': focus,
        'daily_goal_minutes': dailyGoalMinutes,
      };

  factory PracticeProfile.fromRow(Map<String, Object?> row) => PracticeProfile(
        name: row['name'] as String,
        focus: row['focus'] as String,
        dailyGoalMinutes: row['daily_goal_minutes'] as int,
      );
}