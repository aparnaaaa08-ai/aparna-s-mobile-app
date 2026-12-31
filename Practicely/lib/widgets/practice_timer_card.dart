import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/practice_session.dart';
import '../services/practice_database.dart';
import '../theme/app_theme.dart';

class PracticeTimerCard extends StatefulWidget {
  const PracticeTimerCard({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<PracticeTimerCard> createState() => _PracticeTimerCardState();
}

class _PracticeTimerCardState extends State<PracticeTimerCard> {
  final _activityController = TextEditingController();
  final _stopwatch = Stopwatch();
  Timer? _ticker;
  DateTime? _startedAt;
  bool _running = false;
  bool _activityRequired = false;
  bool _saving = false;

  void _start() {
    final activity = _activityController.text.trim();
    if (activity.isEmpty) {
      setState(() => _activityRequired = true);
      return;
    }
    setState(() {
      _activityRequired = false;
      _startedAt = DateTime.now();
      _running = true;
    });
    _stopwatch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _pause() {
    _stopwatch.stop();
    _ticker?.cancel();
    setState(() => _running = false);
  }

  void _resume() {
    _stopwatch.start();
    setState(() => _running = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _saveAndStop() async {
    _stopwatch.stop();
    _ticker?.cancel();
    final elapsed = _stopwatch.elapsed;
    if (elapsed.inSeconds == 0 || _startedAt == null) {
      _reset(clearTitle: true);
      return;
    }
    setState(() => _saving = true);
    final minutes = (elapsed.inSeconds / 60).ceil();
    try {
      await PracticeDatabase.instance.addSession(
        PracticeSession(
          title: _activityController.text.trim(),
          practicedAt: _startedAt!,
          durationMinutes: minutes,
          notes: '',
        ),
      );
      if (!mounted) return;
      _reset(clearTitle: true);
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved $minutes minute${minutes == 1 ? '' : 's'}'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session could not be saved.')),
      );
    }
  }

  void _reset({bool clearTitle = false}) {
    _ticker?.cancel();
    _stopwatch
      ..stop()
      ..reset();
    if (clearTitle) {
      _activityController.clear();
    }
    setState(() {
      _startedAt = null;
      _running = false;
      _saving = false;
    });
  }

  String get _elapsedLabel {
    final elapsed = _stopwatch.elapsed;
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _activityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: AppTheme.brandGradient,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Practice timer',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _activityController,
          enabled: _startedAt == null,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            labelText: 'Skill or activity name',
            errorText: _activityRequired ? 'Enter a skill or activity' : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (_) {
            if (_activityRequired) setState(() => _activityRequired = false);
          },
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            _elapsedLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            if (_startedAt == null)
              Expanded(
                child: FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                  ),
                ),
              )
            else ...[
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _saving ? null : (_running ? _pause : _resume),
                  icon: Icon(
                    _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(_running ? 'Pause' : 'Resume'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _saving ? null : () => _reset(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveAndStop,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded),
                  label: const Text('Save'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentEmerald,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}
