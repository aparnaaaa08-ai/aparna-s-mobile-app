import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/practice_profile.dart';
import '../models/practice_session.dart';
import '../services/practice_database.dart';

class DashboardHomeTab extends StatelessWidget {
  const DashboardHomeTab({
    super.key,
    required this.profile,
    required this.sessions,
    required this.loading,
    required this.onAdd,
    required this.onShowPractice,
  });

  final PracticeProfile? profile;
  final List<PracticeSession> sessions;
  final bool loading;
  final VoidCallback onAdd;
  final VoidCallback onShowPractice;

  @override
  Widget build(BuildContext context) {
    final todayNow = DateTime.now();
    final today = DateTime(todayNow.year, todayNow.month, todayNow.day);
    final todayMinutes = sessions
        .where((session) => _sameDay(session.practicedAt, today))
        .fold<int>(0, (total, session) => total + session.durationMinutes);
    final streak = _currentStreak(sessions, today);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      children: [
        Row(
          children: [
            const _BrandMark(),
            const SizedBox(width: 11),
            const Text(
              'Practicely',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (profile != null)
              Text(
                profile!.name.split(' ').first,
                style: const TextStyle(color: Color(0xFF68718B)),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5F4BCB), Color(0xFF4D7FE1)],
            ),
            borderRadius: BorderRadius.circular(8),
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
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFFD18B),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '$streak day${streak == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'current streak',
                    style: TextStyle(color: Color(0xFFE2E5FF), fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _panelDecoration,
          child: Row(
            children: [
              SizedBox(
                width: 58,
                height: 58,
                child: CircularProgressIndicator(
                  value: loading
                      ? null
                      : profile == null || profile!.dailyGoalMinutes == 0
                          ? 0
                          : (todayMinutes / profile!.dailyGoalMinutes)
                              .clamp(0, 1)
                              .toDouble(),
                  strokeWidth: 6,
                  backgroundColor: const Color(0xFFE9EAF4),
                  color: const Color(0xFF6554D9),
                  strokeCap: StrokeCap.round,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily goal',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      loading
                          ? 'Loading your progress'
                          : '$todayMinutes / ${profile?.dailyGoalMinutes ?? 0} min today',
                      style: const TextStyle(color: Color(0xFF68718B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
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
          _EmptyPanel(
            title: 'No sessions yet',
            detail: 'Start your practice history with a session.',
          )
        else
          ...sessions.take(3).map((session) => PracticeSessionTile(session: session)),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add session'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF6554D9),
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ],
    );
  }
}

class PracticeListTab extends StatelessWidget {
  const PracticeListTab({
    super.key,
    required this.sessions,
    required this.loading,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onTimerSaved,
  });

  final List<PracticeSession> sessions;
  final bool loading;
  final VoidCallback onAdd;
  final ValueChanged<PracticeSession> onEdit;
  final ValueChanged<PracticeSession> onDelete;
  final VoidCallback onTimerSaved;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          const _TabTitle(title: 'Practice', subtitle: 'Your activity log'),
          const SizedBox(height: 18),
          _PracticeTimer(onSaved: onTimerSaved),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add activity'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF6554D9),
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 18),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (sessions.isEmpty)
            const _EmptyPanel(
              title: 'No activities yet',
              detail: 'Activities you enter will appear here.',
            )
          else
            ...sessions.map(
              (session) => PracticeSessionTile(
                session: session,
                onEdit: () => onEdit(session),
                onDelete: () => onDelete(session),
              ),
            ),
        ],
      );
}

class _PracticeTimer extends StatefulWidget {
  const _PracticeTimer({required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<_PracticeTimer> createState() => _PracticeTimerState();
}

class _PracticeTimerState extends State<_PracticeTimer> {
  final _activityController = TextEditingController();
  final _stopwatch = Stopwatch();
  Timer? _ticker;
  DateTime? _startedAt;
  bool _running = false;
  bool _activityRequired = false;
  bool _saving = false;

  void _start() {
    final activity = _activityController.text.trim();
    if (activity.isEmpty) {
      setState(() => _activityRequired = true);
      return;
    }
    setState(() {
      _activityRequired = false;
      _startedAt = DateTime.now();
      _running = true;
    });
    _stopwatch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _pause() {
    _stopwatch.stop();
    _ticker?.cancel();
    setState(() => _running = false);
  }

  void _resume() {
    _stopwatch.start();
    setState(() => _running = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _stop() async {
    _stopwatch.stop();
    _ticker?.cancel();
    final elapsed = _stopwatch.elapsed;
    if (elapsed.inSeconds == 0 || _startedAt == null) {
      _reset();
      return;
    }
    setState(() => _saving = true);
    final minutes = (elapsed.inSeconds / 60).ceil();
    try {
      await PracticeDatabase.instance.addSession(
        PracticeSession(
          title: _activityController.text.trim(),
          practicedAt: _startedAt!,
          durationMinutes: minutes,
          notes: '',
        ),
      );
      if (!mounted) return;
      _reset();
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved $minutes minute${minutes == 1 ? '' : 's'}')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session could not be saved.')),
      );
    }
  }

  void _reset() {
    _ticker?.cancel();
    _stopwatch
      ..stop()
      ..reset();
    _activityController.clear();
    setState(() {
      _startedAt = null;
      _running = false;
      _saving = false;
    });
  }

  String get _elapsedLabel {
    final elapsed = _stopwatch.elapsed;
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _activityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5F4BCB), Color(0xFF4D7FE1)],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Practice timer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _activityController,
              enabled: _startedAt == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Activity name',
                errorText: _activityRequired ? 'Enter an activity name' : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) {
                if (_activityRequired) setState(() => _activityRequired = false);
              },
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                _elapsedLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_startedAt == null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF5947CC),
                      ),
                    ),
                  )
                else ...[
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _saving ? null : (_running ? _pause : _resume),
                      icon: Icon(
                        _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      ),
                      label: Text(_running ? 'Pause' : 'Resume'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF5947CC),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _stop,
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.stop_rounded),
                      label: const Text('Stop'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
}

class PracticeCalendarTab extends StatefulWidget {
  const PracticeCalendarTab({
    super.key,
    required this.sessions,
    required this.loading,
  });

  final List<PracticeSession> sessions;
  final bool loading;

  @override
  State<PracticeCalendarTab> createState() => _PracticeCalendarTabState();
}

class _PracticeCalendarTabState extends State<PracticeCalendarTab> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final dailySessions = widget.sessions
        .where((session) => _sameDay(session.practicedAt, _selectedDate))
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const _TabTitle(title: 'Calendar', subtitle: 'Browse by practice date'),
        const SizedBox(height: 16),
        Container(
          decoration: _panelDecoration,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),
            onDateChanged: (date) => setState(() => _selectedDate = date),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          MaterialLocalizations.of(context).formatFullDate(_selectedDate),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        if (widget.loading)
          const Center(child: CircularProgressIndicator())
        else if (dailySessions.isEmpty)
          const _EmptyPanel(title: 'No activities on this date')
        else
          ...dailySessions.map((session) => PracticeSessionTile(session: session)),
      ],
    );
  }
}

class PracticeProgressTab extends StatelessWidget {
  const PracticeProgressTab({
    super.key,
    required this.sessions,
    required this.profile,
  });

  final List<PracticeSession> sessions;
  final PracticeProfile? profile;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final totalMinutes = sessions.fold<int>(
      0,
      (total, session) => total + session.durationMinutes,
    );
    final weekStart = today.subtract(const Duration(days: 6));
    final week = List<int>.generate(7, (index) {
      final date = weekStart.add(Duration(days: index));
      return sessions
          .where((session) => _sameDay(session.practicedAt, date))
          .fold<int>(0, (total, session) => total + session.durationMinutes);
    });
    final maxMinutes = week.fold<int>(0, (a, b) => a > b ? a : b);
    final streak = _currentStreak(sessions, today);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const _TabTitle(title: 'Progress', subtitle: 'Your practice over time'),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.edit_note_rounded,
                label: 'Sessions',
                value: '${sessions.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.local_fire_department_rounded,
                label: 'Current streak',
                value: '$streak days',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _MetricCard(
          icon: Icons.timer_outlined,
          label: 'Total time',
          value: '${totalMinutes ~/ 60}h ${totalMinutes % 60}m',
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _panelDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Last 7 days',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              ...List.generate(7, (index) {
                final date = weekStart.add(Duration(days: index));
                final minutes = week[index];
                final fraction = maxMinutes == 0 ? 0.0 : minutes / maxMinutes;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1],
                          style: const TextStyle(color: Color(0xFF68718B)),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: fraction,
                            minHeight: 9,
                            backgroundColor: const Color(0xFFE9EAF4),
                            color: const Color(0xFF6554D9),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '$minutes m',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: Color(0xFF68718B),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        if (profile != null) ...[
          const SizedBox(height: 14),
          Text(
            'Daily goal: ${profile!.dailyGoalMinutes} minutes',
            style: const TextStyle(color: Color(0xFF68718B)),
          ),
        ],
      ],
    );
  }
}

class PracticeProfileTab extends StatelessWidget {
  const PracticeProfileTab({
    super.key,
    required this.profile,
    required this.onEdit,
  });

  final PracticeProfile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final current = profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const _TabTitle(title: 'Profile', subtitle: 'Your practice details'),
        const SizedBox(height: 18),
        if (current == null)
          const _EmptyPanel(title: 'Profile details unavailable')
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _panelDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFFEDEBFF),
                  child: Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: Color(0xFF6554D9),
                  ),
                ),
                const SizedBox(height: 18),
                _ProfileValue(label: 'Name', value: current.name),
                _ProfileValue(label: 'Practice focus', value: current.focus),
                _ProfileValue(
                  label: 'Daily goal',
                  value: '${current.dailyGoalMinutes} minutes',
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profile'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class PracticeSessionTile extends StatelessWidget {
  const PracticeSessionTile({
    super.key,
    required this.session,
    this.onEdit,
    this.onDelete,
  });

  final PracticeSession session;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatMediumDate(
      session.practicedAt,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE1E5F0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(13, 4, 4, 4),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEDEBFF),
          child: Icon(Icons.check_rounded, color: Color(0xFF6554D9)),
        ),
        title: Text(
          session.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          session.notes.isEmpty
              ? '$date  ·  ${session.durationMinutes} min'
              : '$date  ·  ${session.durationMinutes} min\n${session.notes}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: session.notes.isNotEmpty,
        trailing: onEdit == null && onDelete == null
            ? null
            : SizedBox(
                width: 88,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Edit activity',
                        icon: const Icon(Icons.edit_outlined, size: 20),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete activity',
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6554D9), Color(0xFF4F83E8)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.edit_note_rounded, color: Colors.white),
      );
}

class _TabTitle extends StatelessWidget {
  const _TabTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF68718B))),
        ],
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: _panelDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF6554D9)),
            const SizedBox(height: 11),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(color: Color(0xFF68718B))),
          ],
        ),
      );
}

class _ProfileValue extends StatelessWidget {
  const _ProfileValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF68718B))),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.title,
    this.detail,
  });

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        decoration: _panelDecoration,
        child: Column(
          children: [
            const Icon(Icons.edit_note_rounded, color: Color(0xFF6554D9), size: 36),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (detail != null) ...[
              const SizedBox(height: 5),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF68718B)),
              ),
            ],
          ],
        ),
      );
}

bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

int _currentStreak(List<PracticeSession> sessions, DateTime today) {
  final days = sessions
      .map((session) => DateTime(
            session.practicedAt.year,
            session.practicedAt.month,
            session.practicedAt.day,
          ))
      .toSet();
  var current = days.contains(today) ? today : today.subtract(const Duration(days: 1));
  if (!days.contains(current)) return 0;
  var count = 0;
  while (days.contains(current)) {
    count++;
    current = current.subtract(const Duration(days: 1));
  }
  return count;
}

final _panelDecoration = BoxDecoration(
  color: Colors.white,
  border: Border.all(color: const Color(0xFFE1E5F0)),
  borderRadius: BorderRadius.circular(8),
);