import 'package:material_ui/material_ui.dart';

import '../../models/practice_metrics.dart';
import '../../models/practice_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_panels.dart';
import '../../widgets/practice_month_grid.dart';
import '../../widgets/practice_session_tile.dart';

class PracticeCalendarTab extends StatefulWidget {
  const PracticeCalendarTab({
    super.key,
    required this.sessions,
    required this.loading,
    this.onEdit,
    this.onDelete,
  });

  final List<PracticeSession> sessions;
  final bool loading;
  final ValueChanged<PracticeSession>? onEdit;
  final ValueChanged<PracticeSession>? onDelete;

  @override
  State<PracticeCalendarTab> createState() => _PracticeCalendarTabState();
}

class _PracticeCalendarTabState extends State<PracticeCalendarTab> {
  DateTime _selectedDate = DateTime.now();
  DateTime _displayedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  @override
  Widget build(BuildContext context) {
    final dailySessions = widget.sessions
        .where(
          (session) =>
              PracticeMetrics.sameDay(session.practicedAt, _selectedDate),
        )
        .toList();
    final dayMinutes = PracticeMetrics.minutesOnDate(
      widget.sessions,
      _selectedDate,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const TabTitle(
          title: 'Calendar',
          subtitle: 'Completed and missed days',
        ),
        const SizedBox(height: 16),
        PracticeMonthGrid(
          month: _displayedMonth,
          selectedDate: _selectedDate,
          sessions: widget.sessions,
          onSelectDate: (date) => setState(() => _selectedDate = date),
          onChangeMonth: (delta) {
            setState(() {
              _displayedMonth = DateTime(
                _displayedMonth.year,
                _displayedMonth.month + delta,
              );
              _selectedDate = DateTime(
                _displayedMonth.year,
                _displayedMonth.month,
                1,
              );
            });
          },
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            CalendarLegend(color: AppColors.primary, label: 'Completed'),
            SizedBox(width: 18),
            CalendarLegend(color: AppColors.missedBackground, label: 'Missed'),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatFullDate(_selectedDate),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (dayMinutes > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$dayMinutes min',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (widget.loading)
          const Center(child: CircularProgressIndicator())
        else if (dailySessions.isEmpty)
          const EmptyPanel(title: 'No activities on this date')
        else
          ...dailySessions.map(
            (session) => PracticeSessionTile(
              session: session,
              onEdit: widget.onEdit == null
                  ? null
                  : () => widget.onEdit!(session),
              onDelete: widget.onDelete == null
                  ? null
                  : () => widget.onDelete!(session),
            ),
          ),
      ],
    );
  }
}
