import 'package:material_ui/material_ui.dart';

import '../../models/practice_metrics.dart';
import '../../models/practice_session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_panels.dart';
import '../../widgets/practice_session_tile.dart';
import '../../widgets/practice_timer_card.dart';

enum _SessionSort { newest, oldest, longest, shortest, title }

enum _SessionFilter { all, today, thisWeek, thisMonth }

class PracticeListTab extends StatefulWidget {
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
  State<PracticeListTab> createState() => _PracticeListTabState();
}

class _PracticeListTabState extends State<PracticeListTab> {
  String _searchQuery = '';
  _SessionSort _sort = _SessionSort.newest;
  _SessionFilter _filter = _SessionFilter.all;

  List<PracticeSession> get _visibleSessions {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(today.year, today.month);

    final filtered = widget.sessions.where((session) {
      final matchesQuery =
          _searchQuery.isEmpty ||
          session.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          session.notes.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesQuery) return false;

      return switch (_filter) {
        _SessionFilter.all => true,
        _SessionFilter.today => PracticeMetrics.sameDay(
          session.practicedAt,
          today,
        ),
        _SessionFilter.thisWeek => !session.practicedAt.isBefore(weekStart),
        _SessionFilter.thisMonth => !session.practicedAt.isBefore(monthStart),
      };
    }).toList();

    filtered.sort((a, b) {
      return switch (_sort) {
        _SessionSort.newest => b.practicedAt.compareTo(a.practicedAt),
        _SessionSort.oldest => a.practicedAt.compareTo(b.practicedAt),
        _SessionSort.longest => b.durationMinutes.compareTo(a.durationMinutes),
        _SessionSort.shortest => a.durationMinutes.compareTo(b.durationMinutes),
        _SessionSort.title => a.title.toLowerCase().compareTo(
          b.title.toLowerCase(),
        ),
      };
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleSessions;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const TabTitle(title: 'Practice', subtitle: 'Timer & activity log'),
        const SizedBox(height: 18),
        PracticeTimerCard(onSaved: widget.onTimerSaved),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: widget.onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add activity'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search sessions or notes...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) => setState(() => _searchQuery = value.trim()),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _SessionFilter.values.map((filter) {
                    final label = switch (filter) {
                      _SessionFilter.all => 'All',
                      _SessionFilter.today => 'Today',
                      _SessionFilter.thisWeek => 'Week',
                      _SessionFilter.thisMonth => 'Month',
                    };
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(label),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            PopupMenuButton<_SessionSort>(
              tooltip: 'Sort sessions',
              initialValue: _sort,
              onSelected: (value) => setState(() => _sort = value),
              icon: const Icon(Icons.sort_rounded),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _SessionSort.newest,
                  child: Text('Newest first'),
                ),
                PopupMenuItem(
                  value: _SessionSort.oldest,
                  child: Text('Oldest first'),
                ),
                PopupMenuItem(
                  value: _SessionSort.longest,
                  child: Text('Longest duration'),
                ),
                PopupMenuItem(
                  value: _SessionSort.shortest,
                  child: Text('Shortest duration'),
                ),
                PopupMenuItem(
                  value: _SessionSort.title,
                  child: Text('Skill A-Z'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.loading)
          const Center(child: CircularProgressIndicator())
        else if (visible.isEmpty)
          const EmptyPanel(
            title: 'No matching activities',
            detail: 'Activities you enter will appear here.',
          )
        else
          ...visible.map(
            (session) => PracticeSessionTile(
              session: session,
              onEdit: () => widget.onEdit(session),
              onDelete: () => widget.onDelete(session),
            ),
          ),
      ],
    );
  }
}
