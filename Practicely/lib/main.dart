import 'package:material_ui/material_ui.dart';

import 'app/practicely_app.dart';
import 'services/practice_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = PracticeDatabase.instance;
  final onboardingComplete = await database.hasCompletedOnboarding();
  final hasProfile = await database.getProfile() != null;
  final themeMode = await database.getThemeMode();
  runApp(
    PracticelyApp(
      showOnboarding: !onboardingComplete,
      needsProfile: !hasProfile,
      initialThemeMode: themeMode,
    ),
  );
}
