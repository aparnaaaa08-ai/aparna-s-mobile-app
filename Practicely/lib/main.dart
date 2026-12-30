import 'package:material_ui/material_ui.dart';

import 'screens/onboarding_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/practicely_home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/practice_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = PracticeDatabase.instance;
  final onboardingComplete = await database.hasCompletedOnboarding();
  final hasProfile = await database.getProfile() != null;
  runApp(
    PracticelyApp(
      showOnboarding: !onboardingComplete,
      needsProfile: !hasProfile,
    ),
  );
}

class PracticelyApp extends StatelessWidget {
  const PracticelyApp({
    super.key,
    this.showOnboarding = true,
    this.needsProfile = true,
  });

  final bool showOnboarding;
  final bool needsProfile;

  @override
  Widget build(BuildContext context) {
    const home = PracticelyHomeScreen();
    final profileSetup = ProfileSetupScreen(nextScreen: home);
    final firstScreen = showOnboarding
        ? OnboardingScreen(
            onComplete: PracticeDatabase.instance.completeOnboarding,
            nextScreen: needsProfile ? profileSetup : home,
          )
        : needsProfile
        ? profileSetup
        : home;

    return MaterialApp(
      title: 'Practicely',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: const Color(0xFF6554D9),
              brightness: Brightness.light,
            ).copyWith(
              primary: const Color(0xFF6554D9),
              secondary: const Color(0xFF4F83E8),
              surface: const Color(0xFFF9FAFF),
            ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
      ),
      home: SplashScreen(nextScreen: firstScreen),
    );
  }
}
