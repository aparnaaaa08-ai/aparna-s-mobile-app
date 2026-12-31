import 'practice_session.dart';

enum PracticeDayStatus { completed, missed, today, future, untracked }

abstract final class PracticeMetrics {
  static bool sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  static int minutesOnDate(List<PracticeSession> sessions, DateTime date) =>
      sessions
          .where((session) => sameDay(session.practicedAt, date))
          .fold(0, (total, session) => total + session.durationMinutes);

  static int sessionCountOnDate(
    List<PracticeSession> sessions,
    DateTime date,
  ) => sessions.where((session) => sameDay(session.practicedAt, date)).length;

  static int totalMinutes(List<PracticeSession> sessions) =>
      sessions.fold(0, (total, session) => total + session.durationMinutes);

  static int minutesInRange(
    List<PracticeSession> sessions, {
    required DateTime start,
    required DateTime endExclusive,
  }) => sessions
      .where(
        (session) =>
            !session.practicedAt.isBefore(start) &&
            session.practicedAt.isBefore(endExclusive),
      )
      .fold(0, (total, session) => total + session.durationMinutes);

  static PracticeDayStatus statusForDate(
    List<PracticeSession> sessions, {
    required DateTime date,
    required DateTime today,
  }) {
    final selectedDay = _dateOnly(date);
    final currentDay = _dateOnly(today);
    if (sessionCountOnDate(sessions, selectedDay) > 0) {
      return PracticeDayStatus.completed;
    }
    if (selectedDay.isAfter(currentDay)) return PracticeDayStatus.future;
    if (selectedDay == currentDay) return PracticeDayStatus.today;

    DateTime? firstPracticeDay;
    for (final session in sessions) {
      final sessionDay = _dateOnly(session.practicedAt);
      if (firstPracticeDay == null || sessionDay.isBefore(firstPracticeDay)) {
        firstPracticeDay = sessionDay;
      }
    }
    if (firstPracticeDay == null || selectedDay.isBefore(firstPracticeDay)) {
      return PracticeDayStatus.untracked;
    }
    return PracticeDayStatus.missed;
  }

  static int currentStreak(
    List<PracticeSession> sessions, {
    required DateTime today,
  }) {
    final practiceDays = sessions
        .map((session) => _dateOnly(session.practicedAt))
        .toSet();
    var currentDay = _dateOnly(today);
    if (!practiceDays.contains(currentDay)) {
      currentDay = currentDay.subtract(const Duration(days: 1));
    }
    if (!practiceDays.contains(currentDay)) return 0;

    var count = 0;
    while (practiceDays.contains(currentDay)) {
      count++;
      currentDay = currentDay.subtract(const Duration(days: 1));
    }
    return count;
  }

  static int longestStreak(List<PracticeSession> sessions) {
    if (sessions.isEmpty) return 0;
    final sortedDays = sessions
        .map((session) => _dateOnly(session.practicedAt))
        .toSet()
        .toList()
      ..sort();

    var best = 1;
    var run = 1;
    for (var i = 1; i < sortedDays.length; i++) {
      final difference = sortedDays[i].difference(sortedDays[i - 1]).inDays;
      if (difference == 1) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  static Map<int, int> minutesByDayInMonth(
    List<PracticeSession> sessions,
    DateTime month,
  ) {
    final totals = <int, int>{};
    for (final session in sessions) {
      if (session.practicedAt.year == month.year &&
          session.practicedAt.month == month.month) {
        final day = session.practicedAt.day;
        totals[day] = (totals[day] ?? 0) + session.durationMinutes;
      }
    }
    return totals;
  }

  static List<int> minutesForLastSevenDays(
    List<PracticeSession> sessions, {
    required DateTime lastDay,
  }) {
    final finalDate = _dateOnly(lastDay);
    final firstDate = finalDate.subtract(const Duration(days: 6));
    return List<int>.generate(7, (index) {
      final date = firstDate.add(Duration(days: index));
      return minutesOnDate(sessions, date);
    });
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
