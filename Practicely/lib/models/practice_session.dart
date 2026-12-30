class PracticeSession {
  const PracticeSession({
    this.id,
    required this.title,
    required this.practicedAt,
    required this.durationMinutes,
    required this.notes,
  });

  final int? id;
  final String title;
  final DateTime practicedAt;
  final int durationMinutes;
  final String notes;

  Map<String, Object?> toRow() => {
        'title': title,
        'practiced_at': practicedAt.toIso8601String(),
        'duration_minutes': durationMinutes,
        'notes': notes,
      };

  factory PracticeSession.fromRow(Map<String, Object?> row) => PracticeSession(
        id: row['id'] as int,
        title: row['title'] as String,
        practicedAt: DateTime.parse(row['practiced_at'] as String),
        durationMinutes: row['duration_minutes'] as int,
        notes: row['notes'] as String,
      );
}