import 'package:material_ui/material_ui.dart';

import '../models/practice_skill.dart';
import '../services/practice_database.dart';
import '../theme/app_theme.dart';
import '../widgets/common_panels.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key, this.onChanged});

  final VoidCallback? onChanged;

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  List<PracticeSkill> _skills = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final skills = await PracticeDatabase.instance.getSkills();
      if (!mounted) return;
      setState(() {
        _skills = skills;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openSkillDialog({PracticeSkill? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final categoryController = TextEditingController(
      text: existing?.category ?? '',
    );
    var selectedColor = existing?.colorValue ?? AppColors.skillPalette.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add skill' : 'Edit skill'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Skill name',
                      hintText: 'e.g. Guitar, Flutter, Spanish',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a skill name'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: categoryController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Category (optional)',
                      hintText: 'e.g. Music, Coding, Language',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Color tag',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AppColors.skillPalette.map((colorValue) {
                      final isSelected = colorValue == selectedColor;
                      return GestureDetector(
                        onTap: () =>
                            setDialogState(() => selectedColor = colorValue),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Color(colorValue),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final skill = PracticeSkill(
                  id: existing?.id,
                  name: nameController.text.trim(),
                  category: categoryController.text.trim(),
                  colorValue: selectedColor,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );
                try {
                  if (existing == null) {
                    await PracticeDatabase.instance.addSkill(skill);
                  } else {
                    await PracticeDatabase.instance.updateSkill(skill);
                  }
                  if (context.mounted) Navigator.pop(context, true);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not save skill.')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    categoryController.dispose();

    if (saved == true) {
      await _load();
      widget.onChanged?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Skill added' : 'Skill updated'),
          ),
        );
      }
    }
  }

  Future<void> _deleteSkill(PracticeSkill skill) async {
    final id = skill.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete skill?'),
        content: Text('Remove "${skill.name}" from your skills?'),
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
    await PracticeDatabase.instance.deleteSkill(id);
    await _load();
    widget.onChanged?.call();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Skill deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage skills')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSkillDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add skill'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _skills.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                EmptyPanel(
                  title: 'No skills added yet',
                  detail:
                      'Add skills you are practicing so you can tag sessions and track goals.',
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              itemCount: _skills.length,
              itemBuilder: (context, index) {
                final skill = _skills[index];
                final color = Color(skill.colorValue);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: AppTheme.panelDecorationFor(context),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.16),
                      child: Icon(Icons.star_rounded, color: color),
                    ),
                    title: Text(
                      skill.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: skill.category.isEmpty
                        ? null
                        : Text(skill.category),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit skill',
                          onPressed: () => _openSkillDialog(existing: skill),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                        IconButton(
                          tooltip: 'Delete skill',
                          onPressed: () => _deleteSkill(skill),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
