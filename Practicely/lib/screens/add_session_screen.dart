import 'package:material_ui/material_ui.dart';

import '../models/practice_session.dart';
import '../models/practice_skill.dart';
import '../services/practice_database.dart';

class AddSessionScreen extends StatefulWidget {
  const AddSessionScreen({super.key, this.session});

  final PracticeSession? session;

  @override
  State<AddSessionScreen> createState() => _AddSessionScreenState();
}

class _AddSessionScreenState extends State<AddSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _activity = TextEditingController();
  final _duration = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _date;
  bool _saving = false;
  List<PracticeSkill> _skills = [];

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    if (session != null) {
      _activity.text = session.title;
      _duration.text = session.durationMinutes.toString();
      _notes.text = session.notes;
      _date = session.practicedAt;
    } else {
      _date = DateTime.now();
    }
    _loadSkills();
  }

  Future<void> _loadSkills() async {
    try {
      final skills = await PracticeDatabase.instance.getSkills();
      if (mounted) setState(() => _skills = skills);
    } catch (_) {
      // Optional skill chips fail silently.
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _date == null) {
      setState(() {});
      return;
    }
    setState(() => _saving = true);
    final session = PracticeSession(
      id: widget.session?.id,
      title: _activity.text.trim(),
      practicedAt: _date!,
      durationMinutes: int.parse(_duration.text.trim()),
      notes: _notes.text.trim(),
    );
    try {
      if (widget.session == null) {
        await PracticeDatabase.instance.addSession(session);
      } else {
        await PracticeDatabase.instance.updateSession(session);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this session.')),
      );
    }
  }

  @override
  void dispose() {
    _activity.dispose();
    _duration.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.session == null ? 'New session' : 'Edit session'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_skills.isNotEmpty) ...[
            const Text(
              'Quick-pick skill',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _skills.map((skill) {
                final selected =
                    _activity.text.trim().toLowerCase() ==
                    skill.name.toLowerCase();
                return ChoiceChip(
                  label: Text(skill.name),
                  selected: selected,
                  onSelected: (_) => setState(() => _activity.text = skill.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _activity,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Skill or activity name',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a skill or activity name'
                : null,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final today = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _date ?? today,
                firstDate: DateTime(2000),
                lastDate: today,
              );
              if (picked != null) setState(() => _date = picked);
            },
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              _date == null
                  ? 'Choose date'
                  : MaterialLocalizations.of(context).formatMediumDate(_date!),
            ),
          ),
          if (_date == null)
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 5),
              child: Text('Select the session date'),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _duration,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Duration in minutes',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final minutes = int.tryParse(value?.trim() ?? '');
              return minutes == null || minutes <= 0
                  ? 'Enter a duration greater than zero'
                  : null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notes,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Personal notes',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: Icon(widget.session == null ? Icons.add : Icons.save),
            label: Text(_saving ? 'Saving' : 'Save session'),
          ),
        ],
      ),
    ),
  );
}
