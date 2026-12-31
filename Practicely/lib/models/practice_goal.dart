enum GoalPeriod { daily, weekly, monthly, custom }

class PracticeGoal {
  const PracticeGoal({
    this.id,
    required this.title,
    this.skillName = '',
    required this.targetMinutes,
    this.period = GoalPeriod.weekly,
    this.isCompleted = false,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String skillName;
  final int targetMinutes;
  final GoalPeriod period;
  final bool isCompleted;
  final DateTime createdAt;

  PracticeGoal copyWith({
    int? id,
    String? title,
    String? skillName,
    int? targetMinutes,
    GoalPeriod? period,
    bool? isCompleted,
    DateTime? createdAt,
  }) => PracticeGoal(
    id: id ?? this.id,
    title: title ?? this.title,
    skillName: skillName ?? this.skillName,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    period: period ?? this.period,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, Object?> toRow() => {
    'title': title,
    'skill_name': skillName,
    'target_minutes': targetMinutes,
    'period': period.name,
    'is_completed': isCompleted ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
  };

  factory PracticeGoal.fromRow(Map<String, Object?> row) => PracticeGoal(
    id: row['id'] as int,
    title: row['title'] as String,
    skillName: (row['skill_name'] as String?) ?? '',
    targetMinutes: row['target_minutes'] as int,
    period: GoalPeriod.values.firstWhere(
      (value) => value.name == row['period'],
      orElse: () => GoalPeriod.weekly,
    ),
    isCompleted: (row['is_completed'] as int) == 1,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}
