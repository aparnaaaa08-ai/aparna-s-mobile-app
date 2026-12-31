import 'package:material_ui/material_ui.dart';

import '../models/practice_goal.dart';
import '../models/practice_metrics.dart';
import '../models/practice_session.dart';
import '../services/practice_database.dart';
import '../theme/app_theme.dart';
import '../widgets/common_panels.dart';

enum _GoalFilter { all, active, completed }

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, this.onChanged});

  final VoidCallback? onChanged;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  List<PracticeGoal> _goals = [];
  List<PracticeSession> _sessions = [];
  bool _loading = true;
  String _query = '';
  _GoalFilter _filter = _GoalFilter.all;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = PracticeDatabase.instance;
      final goals = await db.getGoals();
      final sessions = await db.getSessions();
      if (!mounted) return;
      setState(() {
        _goals = goals;
        _sessions = sessions;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _loggedMinutesForGoal(PracticeGoal goal) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final relevant = goal.skillName.trim().isEmpty
        ? _sessions
        : _sessions
              .where(
                (s) =>
                    s.title.toLowerCase().contains(goal.skillName.toLowerCase()),
              )
              .toList();

    return switch (goal.period) {
      GoalPeriod.daily => PracticeMetrics.minutesInRange(
        relevant,
        start: today,
        endExclusive: today.add(const Duration(days: 1)),
      ),
      GoalPeriod.weekly => PracticeMetrics.minutesInRange(
        relevant,
        start: today.subtract(Duration(days: today.weekday - 1)),
        endExclusive: today
            .subtract(Duration(days: today.weekday - 1))
            .add(const Duration(days: 7)),
      ),
      GoalPeriod.monthly => PracticeMetrics.minutesInRange(
        relevant,
        start: DateTime(today.year, today.month),
        endExclusive: DateTime(today.year, today.month + 1),
      ),
      GoalPeriod.custom => PracticeMetrics.totalMinutes(relevant),
    };
  }

  Future<void> _openGoalDialog({PracticeGoal? existing}) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final skillController = TextEditingController(
      text: existing?.skillName ?? '',
    );
    final targetController = TextEditingController(
      text: existing?.targetMinutes.toString() ?? '',
    );
    var period = existing?.period ?? GoalPeriod.weekly;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add goal' : 'Edit goal'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Goal title',
                      hintText: 'e.g. Practice scales 3h/week',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a goal title'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: skillController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Skill filter (optional)',
                      hintText: 'Match sessions with this skill',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: targetController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Target minutes',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      return parsed == null || parsed <= 0
                          ? 'Enter minutes greater than zero'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<GoalPeriod>(
                    initialValue: period,
                    decoration: const InputDecoration(
                      labelText: 'Period',
                      border: OutlineInputBorder(),
                    ),
                    items: GoalPeriod.values
                        .map(
                          (item) => DropdownMenuItem(
                            value: item,
                            child: Text(
                              item.name[0].toUpperCase() +
                                  item.name.substring(1),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => period = value);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final goal = PracticeGoal(
                  id: existing?.id,
                  title: titleController.text.trim(),
                  skillName: skillController.text.trim(),
                  targetMinutes: int.parse(targetController.text.trim()),
                  period: period,
                  isCompleted: existing?.isCompleted ?? false,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );
                try {
                  if (existing == null) {
                    await PracticeDatabase.instance.addGoal(goal);
                  } else {
                    await PracticeDatabase.instance.updateGoal(goal);
                  }
                  if (context.mounted) Navigator.pop(context, true);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not save goal.')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    skillController.dispose();
    targetController.dispose();

    if (saved == true) {
      await _load();
      widget.onChanged?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Goal added' : 'Goal updated'),
          ),
        );
      }
    }
  }

  Future<void> _toggleCompleted(PracticeGoal goal) async {
    await PracticeDatabase.instance.updateGoal(
      goal.copyWith(isCompleted: !goal.isCompleted),
    );
    await _load();
    widget.onChanged?.call();
  }

  Future<void> _deleteGoal(PracticeGoal goal) async {
    final id = goal.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text('Delete "${goal.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await PracticeDatabase.instance.deleteGoal(id);
    await _load();
    widget.onChanged?.call();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Goal deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _goals.where((goal) {
      final matchesQuery =
          _query.isEmpty ||
          goal.title.toLowerCase().contains(_query.toLowerCase()) ||
          goal.skillName.toLowerCase().contains(_query.toLowerCase());
      final matchesFilter = switch (_filter) {
        _GoalFilter.all => true,
        _GoalFilter.active => !goal.isCompleted,
        _GoalFilter.completed => goal.isCompleted,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Personal goals')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openGoalDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add goal'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search goals...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: _GoalFilter.values.map((filter) {
                final label =
                    filter.name[0].toUpperCase() + filter.name.substring(1);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: _filter == filter,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      EmptyPanel(
                        title: 'No matching goals',
                        detail: 'Tap "Add goal" to create a personal target.',
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final goal = filtered[index];
                      final logged = _loggedMinutesForGoal(goal);
                      final progress = (logged / goal.targetMinutes)
                          .clamp(0.0, 1.0);
                      final done =
                          goal.isCompleted || logged >= goal.targetMinutes;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.panelDecorationFor(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: goal.isCompleted,
                                  onChanged: (_) => _toggleCompleted(goal),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        goal.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          decoration: goal.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      Text(
                                        '${goal.period.name.toUpperCase()}${goal.skillName.isEmpty ? '' : ' · ${goal.skillName}'}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.secondaryTextFor(
                                            context,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit goal',
                                  onPressed: () =>
                                      _openGoalDialog(existing: goal),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete goal',
                                  onPressed: () => _deleteGoal(goal),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                backgroundColor: AppTheme.trackColorFor(
                                  context,
                                ),
                                color: done
                                    ? AppColors.accentEmerald
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$logged / ${goal.targetMinutes} min (${(progress * 100).round()}%)',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.secondaryTextFor(context),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
