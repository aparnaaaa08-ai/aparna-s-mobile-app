import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF6554D9);
  static const Color primaryDark = Color(0xFF5947CC);
  static const Color primarySoft = Color(0xFFEDEBFF);
  static const Color secondary = Color(0xFF4F83E8);
  static const Color accentTeal = Color(0xFF14B8A6);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentEmerald = Color(0xFF10B981);

  static const Color surface = Color(0xFFF9FAFF);
  static const Color scaffoldBackground = Color(0xFFF7F8FC);
  static const Color textPrimary = Color(0xFF252943);
  static const Color textSecondary = Color(0xFF68718B);
  static const Color border = Color(0xFFE1E5F0);
  static const Color trackBackground = Color(0xFFE9EAF4);
  static const Color missedBackground = Color(0xFFFCE6E8);
  static const Color missedText = Color(0xFFB34356);

  static const Color darkSurface = Color(0xFF1A1D2E);
  static const Color darkScaffold = Color(0xFF111320);
  static const Color darkBorder = Color(0xFF2B3048);
  static const Color darkTextSecondary = Color(0xFFA2ABC7);
  static const Color darkTrack = Color(0xFF272B40);

  static const List<int> skillPalette = [
    0xFF6554D9,
    0xFF4F83E8,
    0xFF14B8A6,
    0xFF10B981,
    0xFFF59E0B,
    0xFFEC4899,
    0xFF8B5CF6,
    0xFFEF4444,
  ];
}

abstract final class AppTheme {
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5F4BCB), Color(0xFF4D7FE1)],
  );

  static const LinearGradient streakGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
  );

  static const LinearGradient goalsGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5947CC), Color(0xFF5267D8), Color(0xFF4A83E8)],
    stops: [0, 0.55, 1],
  );

  static final BoxDecoration panelDecoration = BoxDecoration(
    color: Colors.white,
    border: Border.all(color: AppColors.border),
    borderRadius: BorderRadius.circular(12),
  );

  static BoxDecoration panelDecorationFor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface : Colors.white,
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.border,
      ),
      borderRadius: BorderRadius.circular(12),
    );
  }

  static Color secondaryTextFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppColors.darkTextSecondary
      : AppColors.textSecondary;

  static Color trackColorFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppColors.darkTrack
      : AppColors.trackBackground;

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
        ),
    scaffoldBackgroundColor: AppColors.scaffoldBackground,
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF8B7DF2),
          secondary: const Color(0xFF6B9CF5),
          surface: AppColors.darkSurface,
        ),
    scaffoldBackgroundColor: AppColors.darkScaffold,
  );
}
