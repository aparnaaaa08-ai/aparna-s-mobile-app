import 'package:material_ui/material_ui.dart';

import '../models/practice_session.dart';
import '../theme/app_theme.dart';

class PracticeSessionTile extends StatelessWidget {
  const PracticeSessionTile({
    super.key,
    required this.session,
    this.onEdit,
    this.onDelete,
  });

  final PracticeSession session;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(session.practicedAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      color: isDark ? AppColors.darkSurface : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(13, 4, 4, 4),
        leading: const CircleAvatar(
          backgroundColor: AppColors.primarySoft,
          child: Icon(Icons.check_rounded, color: AppColors.primary),
        ),
        title: Text(
          session.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          session.notes.isEmpty
              ? '$date  ·  ${session.durationMinutes} min'
              : '$date  ·  ${session.durationMinutes} min\n${session.notes}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: session.notes.isNotEmpty,
        trailing: onEdit == null && onDelete == null
            ? null
            : SizedBox(
                width: 88,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Edit activity',
                        icon: const Icon(Icons.edit_outlined, size: 20),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete activity',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
