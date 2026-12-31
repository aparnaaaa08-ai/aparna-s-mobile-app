import 'package:material_ui/material_ui.dart';

import '../screens/onboarding_screen.dart';
import '../screens/practicely_home_screen.dart';
import '../screens/profile_setup_screen.dart';
import '../screens/splash_screen.dart';
import '../services/practice_database.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';

class PracticelyApp extends StatefulWidget {
  const PracticelyApp({
    super.key,
    this.showOnboarding = true,
    this.needsProfile = true,
    this.initialThemeMode = ThemeMode.light,
  });

  final bool showOnboarding;
  final bool needsProfile;
  final ThemeMode initialThemeMode;

  @override
  State<PracticelyApp> createState() => _PracticelyAppState();
}

class _PracticelyAppState extends State<PracticelyApp> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController = ThemeController(widget.initialThemeMode);
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = PracticelyHomeScreen(themeController: _themeController);
    final profileSetup = ProfileSetupScreen(nextScreen: home);
    final firstScreen = widget.showOnboarding
        ? OnboardingScreen(
            onComplete: PracticeDatabase.instance.completeOnboarding,
            nextScreen: widget.needsProfile ? profileSetup : home,
          )
        : widget.needsProfile
        ? profileSetup
        : home;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeController,
      builder: (context, themeMode, _) => MaterialApp(
        title: 'Practicely',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: SplashScreen(nextScreen: firstScreen),
      ),
    );
  }
}
