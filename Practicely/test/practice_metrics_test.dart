import 'package:flutter_test/flutter_test.dart';
import 'package:practicely/models/practice_metrics.dart';
import 'package:practicely/models/practice_session.dart';

void main() {
  final sessions = [
    PracticeSession(
      title: 'Activity A',
      practicedAt: DateTime(2026, 12, 30, 8),
      durationMinutes: 20,
      notes: '',
    ),
    PracticeSession(
      title: 'Activity B',
      practicedAt: DateTime(2026, 12, 30, 18),
      durationMinutes: 15,
      notes: '',
    ),
    PracticeSession(
      title: 'Activity C',
      practicedAt: DateTime(2026, 12, 29, 12),
      durationMinutes: 10,
      notes: '',
    ),
  ];

  test(
    'daily minutes, daily sessions, and total minutes aggregate records',
    () {
      final today = DateTime(2026, 12, 30);

      expect(PracticeMetrics.minutesOnDate(sessions, today), 35);
      expect(PracticeMetrics.sessionCountOnDate(sessions, today), 2);
      expect(PracticeMetrics.totalMinutes(sessions), 45);
    },
  );

  test('streak counts unique consecutive practice days', () {
    expect(
      PracticeMetrics.currentStreak(sessions, today: DateTime(2026, 12, 30)),
      2,
    );
    expect(
      PracticeMetrics.currentStreak(sessions, today: DateTime(2027, 1, 2)),
      0,
    );
  });

  test('last seven days are ordered oldest to newest', () {
    expect(
      PracticeMetrics.minutesForLastSevenDays(
        sessions,
        lastDay: DateTime(2026, 12, 30),
      ),
      [0, 0, 0, 0, 0, 10, 35],
    );
  });

  test('calendar distinguishes completed, missed, and untracked dates', () {
    final today = DateTime(2027, 1, 1);

    expect(
      PracticeMetrics.statusForDate(
        sessions,
        date: DateTime(2026, 12, 30),
        today: today,
      ),
      PracticeDayStatus.completed,
    );
    expect(
      PracticeMetrics.statusForDate(
        sessions,
        date: DateTime(2026, 12, 31),
        today: today,
      ),
      PracticeDayStatus.missed,
    );
    expect(
      PracticeMetrics.statusForDate(
        sessions,
        date: DateTime(2026, 12, 28),
        today: today,
      ),
      PracticeDayStatus.untracked,
    );
    expect(
      PracticeMetrics.statusForDate(sessions, date: today, today: today),
      PracticeDayStatus.today,
    );
    expect(
      PracticeMetrics.statusForDate(
        sessions,
        date: DateTime(2027, 1, 2),
        today: today,
      ),
      PracticeDayStatus.future,
    );
  });

  test('period totals include the start and exclude the next period', () {
    expect(
      PracticeMetrics.minutesInRange(
        sessions,
        start: DateTime(2026, 12, 30),
        endExclusive: DateTime(2026, 12, 31),
      ),
      35,
    );
    expect(
      PracticeMetrics.minutesInRange(
        sessions,
        start: DateTime(2026, 12, 29),
        endExclusive: DateTime(2026, 12, 31),
      ),
      45,
    );
  });

  test('longestStreak finds the longest consecutive run of practice days', () {
    final multiRunSessions = [
      ...sessions,
      PracticeSession(
        title: 'Run 1',
        practicedAt: DateTime(2026, 12, 10),
        durationMinutes: 15,
        notes: '',
      ),
      PracticeSession(
        title: 'Run 2',
        practicedAt: DateTime(2026, 12, 11),
        durationMinutes: 20,
        notes: '',
      ),
      PracticeSession(
        title: 'Run 3',
        practicedAt: DateTime(2026, 12, 12),
        durationMinutes: 25,
        notes: '',
      ),
    ];

    expect(PracticeMetrics.longestStreak(multiRunSessions), 3);
    expect(PracticeMetrics.longestStreak(const []), 0);
  });

  test('minutesByDayInMonth aggregates daily totals for a given month', () {
    final totals = PracticeMetrics.minutesByDayInMonth(
      sessions,
      DateTime(2026, 12),
    );
    expect(totals[30], 35);
    expect(totals[29], 10);
    expect(totals[28], isNull);
  });
}
