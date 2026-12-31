import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PracticelyLogoMark extends StatelessWidget {
  const PracticelyLogoMark({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('practicely-logo'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF28206D).withValues(alpha: 0.22),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.edit_note_rounded,
            size: size * 0.62,
            color: AppColors.primary,
          ),
          Positioned(
            right: size * 0.1,
            bottom: size * 0.09,
            child: Container(
              width: size * 0.31,
              height: size * 0.31,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6D63E8), AppColors.secondary],
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.21,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.secondary],
      ),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(Icons.edit_note_rounded, color: Colors.white),
  );
}
