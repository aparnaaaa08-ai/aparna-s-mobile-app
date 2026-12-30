import 'package:material_ui/material_ui.dart';

import '../models/practice_profile.dart';
import '../models/practice_session.dart';
import '../services/practice_database.dart';
import 'add_session_screen.dart';
import 'dashboard_tabs.dart';
import 'profile_setup_screen.dart';

class PracticelyHomeScreen extends StatefulWidget {
  const PracticelyHomeScreen({super.key});

  @override
  State<PracticelyHomeScreen> createState() => _PracticelyHomeScreenState();
}

class _PracticelyHomeScreenState extends State<PracticelyHomeScreen> {
  List<PracticeSession> _sessions = [];
  PracticeProfile? _profile;
  int _tabIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final database = PracticeDatabase.instance;
      final profile = await database.getProfile();
      final sessions = await database.getSessions();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _sessions = sessions;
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
    if (saved == true) await _refresh();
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
  }

  Future<void> _editProfile() async {
    final profile = _profile;
    if (profile == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSetupScreen(
          initialProfile: profile,
          nextScreen: const PracticelyHomeScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardHomeTab(
        profile: _profile,
        sessions: _sessions,
        loading: _loading,
        onAdd: () => _openSessionForm(),
        onShowPractice: () => setState(() => _tabIndex = 1),
      ),
      PracticeListTab(
        sessions: _sessions,
        loading: _loading,
        onAdd: () => _openSessionForm(),
        onEdit: (session) => _openSessionForm(session: session),
        onDelete: _deleteSession,
        onTimerSaved: _refresh,
      ),
      PracticeCalendarTab(sessions: _sessions, loading: _loading),
      PracticeProgressTab(sessions: _sessions, profile: _profile),
      PracticeProfileTab(profile: _profile, onEdit: _editProfile),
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
