import 'package:material_ui/material_ui.dart';

import '../../models/practice_profile.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_controller.dart';
import '../../widgets/common_panels.dart';

class PracticeProfileTab extends StatelessWidget {
  const PracticeProfileTab({
    super.key,
    required this.profile,
    required this.themeController,
    required this.skillCount,
    required this.goalCount,
    required this.onEdit,
    required this.onOpenSkills,
    required this.onOpenGoals,
  });

  final PracticeProfile? profile;
  final ThemeController themeController;
  final int skillCount;
  final int goalCount;
  final VoidCallback onEdit;
  final VoidCallback onOpenSkills;
  final VoidCallback onOpenGoals;

  @override
  Widget build(BuildContext context) {
    final current = profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const TabTitle(
          title: 'Profile & Settings',
          subtitle: 'Your practice details and preferences',
        ),
        const SizedBox(height: 18),
        if (current == null)
          const EmptyPanel(title: 'Profile details unavailable')
        else
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.panelDecorationFor(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primarySoft,
                  child: Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 18),
                ProfileValue(label: 'Name', value: current.name),
                ProfileValue(label: 'Practice focus', value: current.focus),
                ProfileValue(
                  label: 'Daily goal',
                  value: '${current.dailyGoalMinutes} minutes',
                ),
                ProfileValue(
                  label: 'Weekly goal',
                  value: current.weeklyGoalMinutes == null
                      ? 'Not set'
                      : '${current.weeklyGoalMinutes} minutes',
                ),
                ProfileValue(
                  label: 'Monthly goal',
                  value: current.monthlyGoalMinutes == null
                      ? 'Not set'
                      : '${current.monthlyGoalMinutes} minutes',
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
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: AppTheme.panelDecorationFor(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Appearance',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeController,
                builder: (context, currentMode, _) => SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined),
                      label: Text('Auto'),
                    ),
                  ],
                  selected: {currentMode},
                  onSelectionChanged: (selection) =>
                      themeController.setThemeMode(selection.first),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: AppTheme.panelDecorationFor(context),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.accentAmber,
                ),
                title: const Text(
                  'Manage skills',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('$skillCount skills saved'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenSkills,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.flag_rounded,
                  color: AppColors.accentEmerald,
                ),
                title: const Text(
                  'Personal goals',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('$goalCount goals tracked'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: onOpenGoals,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
