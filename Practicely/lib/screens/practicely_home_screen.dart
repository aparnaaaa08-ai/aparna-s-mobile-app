import 'package:material_ui/material_ui.dart';

import '../models/practice_goal.dart';
import '../models/practice_profile.dart';
import '../models/practice_session.dart';
import '../models/practice_skill.dart';
import '../services/practice_database.dart';
import '../theme/theme_controller.dart';
import 'add_session_screen.dart';
import 'goals_screen.dart';
import 'profile_setup_screen.dart';
import 'skills_screen.dart';
import 'tabs/calendar_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/practice_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/progress_tab.dart';

class PracticelyHomeScreen extends StatefulWidget {
  const PracticelyHomeScreen({super.key, this.themeController});

  final ThemeController? themeController;

  @override
  State<PracticelyHomeScreen> createState() => _PracticelyHomeScreenState();
}

class _PracticelyHomeScreenState extends State<PracticelyHomeScreen> {
  List<PracticeSession> _sessions = [];
  List<PracticeGoal> _goals = [];
  List<PracticeSkill> _skills = [];
  PracticeProfile? _profile;
  late final ThemeController _fallbackThemeController;
  int _tabIndex = 0;
  bool _loading = true;

  ThemeController get _themeController =>
      widget.themeController ?? _fallbackThemeController;

  @override
  void initState() {
    super.initState();
    _fallbackThemeController = ThemeController();
    _refresh();
  }

  @override
  void dispose() {
    _fallbackThemeController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final database = PracticeDatabase.instance;
      final profile = await database.getProfile();
      final sessions = await database.getSessions();
      final goals = await database.getGoals();
      final skills = await database.getSkills();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _sessions = sessions;
        _goals = goals;
        _skills = skills;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openSessionForm({PracticeSession? session}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddSessionScreen(session: session),
      ),
    );
    if (saved == true) {
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              session == null ? 'Session saved' : 'Session updated',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteSession(PracticeSession session) async {
    final id = session.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete activity?'),
        content: Text('Delete "${session.title}" from your practice log?'),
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
    await PracticeDatabase.instance.deleteSession(id);
    await _refresh();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Session deleted')));
    }
  }

  Future<void> _editProfile() async {
    final profile = _profile;
    if (profile == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProfileSetupScreen(initialProfile: profile),
      ),
    );
    if (updated == true) await _refresh();
  }

  Future<void> _openGoals() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => GoalsScreen(onChanged: _refresh)),
    );
    await _refresh();
  }

  Future<void> _openSkills() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SkillsScreen(onChanged: _refresh),
      ),
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardHomeTab(
        profile: _profile,
        sessions: _sessions,
        goals: _goals,
        loading: _loading,
        onAdd: () => _openSessionForm(),
        onShowPractice: () => setState(() => _tabIndex = 1),
        onOpenGoals: _openGoals,
        onOpenSkills: _openSkills,
      ),
      PracticeListTab(
        sessions: _sessions,
        loading: _loading,
        onAdd: () => _openSessionForm(),
        onEdit: (session) => _openSessionForm(session: session),
        onDelete: _deleteSession,
        onTimerSaved: _refresh,
      ),
      PracticeCalendarTab(
        sessions: _sessions,
        loading: _loading,
        onEdit: (session) => _openSessionForm(session: session),
        onDelete: _deleteSession,
      ),
      PracticeProgressTab(
        sessions: _sessions,
        profile: _profile,
        goals: _goals,
        onOpenGoals: _openGoals,
      ),
      PracticeProfileTab(
        profile: _profile,
        themeController: _themeController,
        skillCount: _skills.length,
        goalCount: _goals.length,
        onEdit: _editProfile,
        onOpenSkills: _openSkills,
        onOpenGoals: _openGoals,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tabIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
