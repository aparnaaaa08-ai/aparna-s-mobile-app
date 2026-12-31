import 'package:material_ui/material_ui.dart';

import '../models/practice_profile.dart';
import '../services/practice_database.dart';
import '../widgets/practicely_logo.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({
    super.key,
    this.nextScreen,
    this.initialProfile,
  });

  final Widget? nextScreen;
  final PracticeProfile? initialProfile;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _focusController = TextEditingController();
  final _goalController = TextEditingController();
  final _weeklyGoalController = TextEditingController();
  final _monthlyGoalController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile;
    _nameController.text = profile?.name ?? '';
    _focusController.text = profile?.focus ?? '';
    _goalController.text = profile?.dailyGoalMinutes.toString() ?? '';
    _weeklyGoalController.text = profile?.weeklyGoalMinutes?.toString() ?? '';
    _monthlyGoalController.text = profile?.monthlyGoalMinutes?.toString() ?? '';
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await PracticeDatabase.instance.saveProfile(
        PracticeProfile(
          name: _nameController.text.trim(),
          focus: _focusController.text.trim(),
          dailyGoalMinutes: int.parse(_goalController.text.trim()),
          weeklyGoalMinutes: int.parse(_weeklyGoalController.text.trim()),
          monthlyGoalMinutes: int.parse(_monthlyGoalController.text.trim()),
        ),
      );
      if (!mounted) return;
      final nextScreen = widget.nextScreen;
      if (nextScreen != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => nextScreen),
        );
      } else {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile could not be saved. Try again.')),
      );
    }
  }

  String? _validateGoal(String? value) {
    final minutes = int.tryParse(value?.trim() ?? '');
    if (minutes == null || minutes <= 0) {
      return 'Enter a goal greater than zero';
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusController.dispose();
    _goalController.dispose();
    _weeklyGoalController.dispose();
    _monthlyGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          children: [
            Row(
              children: [
                const PracticelyLogoMark(size: 44),
                const SizedBox(width: 12),
                Text(
                  'Practicely',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              'Make it yours',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF252943),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set up your profile to personalize your practice space.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF68718B),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 30),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      hintText: 'Enter your name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _focusController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Practice focus',
                      hintText: 'What do you practice?',
                      prefixIcon: Icon(Icons.track_changes_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a practice focus'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _goalController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Daily practice goal',
                      hintText: 'Enter minutes per day',
                      suffixText: 'min',
                      prefixIcon: Icon(Icons.flag_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final minutes = int.tryParse(value?.trim() ?? '');
                      if (minutes == null || minutes <= 0) {
                        return 'Enter a goal greater than zero';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _weeklyGoalController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Weekly practice goal',
                      hintText: 'Enter minutes per week',
                      suffixText: 'min',
                      prefixIcon: Icon(Icons.date_range_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateGoal,
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _monthlyGoalController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Monthly practice goal',
                      hintText: 'Enter minutes per month',
                      suffixText: 'min',
                      prefixIcon: Icon(Icons.calendar_month_rounded),
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateGoal,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _saveProfile,
                      icon: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        _saving
                            ? 'Saving'
                            : widget.initialProfile == null
                            ? 'Save and continue'
                            : 'Save profile',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF6554D9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
