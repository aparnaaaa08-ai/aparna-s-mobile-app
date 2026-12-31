import 'package:material_ui/material_ui.dart';

import '../services/practice_database.dart';

class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController([super.initialMode = ThemeMode.light]);

  Future<void> setThemeMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    try {
      await PracticeDatabase.instance.saveThemeMode(mode);
    } catch (_) {
      // Keep UI responsive even if persistence fails in tests.
    }
  }
}
