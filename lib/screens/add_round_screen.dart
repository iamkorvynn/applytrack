import 'package:material_ui/material_ui.dart';

import '../models/interview_round.dart';
import '../services/application_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Form to add one interview round to an application.
class AddRoundScreen extends StatefulWidget {
  const AddRoundScreen({
    super.key,
    required this.applicationId,
    required this.service,
  });

  final int applicationId;
  final ApplicationService service;

  @override
  State<AddRoundScreen> createState() => _AddRoundScreenState();
}

class _AddRoundScreenState extends State<AddRoundScreen> {
  var _type = RoundType.hr;
  var _outcome = RoundOutcome.scheduled;
  DateTime? _scheduledAt;
  final _interviewerController = TextEditingController();
  final _notesController = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _interviewerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;
    final current = _scheduledAt;
    setState(() {
      _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        current?.hour ?? 10,
        current?.minute ?? 0,
      );
    });
  }

  Future<void> _pickTime() async {
    final current = _scheduledAt ?? DateTime.now();
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduledAt == null
          ? const TimeOfDay(hour: 10, minute: 0)
          : TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    setState(() {
      _scheduledAt = DateTime(
        current.year,
        current.month,
        current.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _composeNotes() {
    final interviewer = _interviewerController.text.trim();
    final notes = _notesController.text.trim();
    if (interviewer.isEmpty) return notes;
    if (notes.isEmpty) return 'Interviewer: $interviewer';
    return 'Interviewer: $interviewer\n$notes';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.service.addRound(
      InterviewRound(
        applicationId: widget.applicationId,
        type: _type,
        scheduledAt: _scheduledAt,
        notes: _composeNotes(),
        outcome: _outcome,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  String _formatTime(BuildContext context, DateTime? dt) {
    if (dt == null) return 'Not set';
    return TimeOfDay.fromDateTime(dt).format(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    return Scaffold(
      appBar: AppBar(title: const Text('Add interview round')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Round Type',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RoundType.values.map((type) {
                        final selected = type == _type;
                        return _ChoicePill(
                          label: type.label,
                          selected: selected,
                          onTap: () => setState(() => _type = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Date & Time',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_scheduledAt != null)
                          TextButton(
                            onPressed: () =>
                                setState(() => _scheduledAt = null),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Clear'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _PickerBox(
                            icon: Icons.calendar_today,
                            value: _scheduledAt == null
                                ? 'Select date'
                                : Formatters.date(_scheduledAt),
                            hasValue: _scheduledAt != null,
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PickerBox(
                            icon: Icons.schedule,
                            value: _scheduledAt == null
                                ? 'Select time'
                                : _formatTime(context, _scheduledAt),
                            hasValue: _scheduledAt != null,
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interviewer',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _interviewerController,
                      decoration: const InputDecoration(
                        hintText: 'Name & role (optional)',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Outcome',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RoundOutcome.values.map((outcome) {
                        final selected = outcome == _outcome;
                        final palette =
                            AppStatusColors.forOutcome(outcome, brightness);
                        return _ChoicePill(
                          label: outcome.label,
                          selected: selected,
                          selectedBackground: palette.background,
                          selectedForeground: palette.foreground,
                          selectedBorder: palette.dot,
                          onTap: () => setState(() => _outcome = outcome),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notes',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        hintText:
                            'Add interview topics, questions asked, or key takeaways...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check, size: 18),
            label: const Text('Add round'),
          ),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedBackground,
    this.selectedForeground,
    this.selectedBorder,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedBackground;
  final Color? selectedForeground;
  final Color? selectedBorder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = selected
        ? (selectedBackground ?? scheme.secondaryContainer)
        : scheme.surfaceContainerLow;
    final fg = selected
        ? (selectedForeground ?? scheme.onSecondaryContainer)
        : scheme.onSurfaceVariant;
    final border = selected
        ? (selectedBorder ?? scheme.secondaryContainer)
        : scheme.outlineVariant.withValues(alpha: 0.6);

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(color: border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.icon,
    required this.value,
    required this.hasValue,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
