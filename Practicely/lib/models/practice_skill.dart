class PracticeSkill {
  const PracticeSkill({
    this.id,
    required this.name,
    this.category = '',
    required this.colorValue,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String category;
  final int colorValue;
  final DateTime createdAt;

  PracticeSkill copyWith({
    int? id,
    String? name,
    String? category,
    int? colorValue,
    DateTime? createdAt,
  }) => PracticeSkill(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    colorValue: colorValue ?? this.colorValue,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, Object?> toRow() => {
    'name': name,
    'category': category,
    'color_value': colorValue,
    'created_at': createdAt.toIso8601String(),
  };

  factory PracticeSkill.fromRow(Map<String, Object?> row) => PracticeSkill(
    id: row['id'] as int,
    name: row['name'] as String,
    category: (row['category'] as String?) ?? '',
    colorValue: row['color_value'] as int,
    createdAt: DateTime.parse(row['created_at'] as String),
  );
}
