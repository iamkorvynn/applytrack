import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/checklist_item.dart';
import '../models/interview_round.dart';
import '../models/job_type.dart';
import '../models/source.dart';
import '../services/application_service.dart';
import '../services/link_service.dart';
import '../theme/app_theme.dart';
import '../utils/application_age.dart';
import '../utils/csv_builder.dart';
import '../utils/formatters.dart';
import '../utils/string_utils.dart';
import '../widgets/checklist_tile.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/prep_template_picker.dart';
import '../widgets/round_tile.dart';
import '../widgets/status_chip.dart';
import 'add_edit_application_screen.dart';
import 'add_round_screen.dart';

/// Full detail: header bento card, interview timeline, notes, prep, actions.
class ApplicationDetailScreen extends StatefulWidget {
  const ApplicationDetailScreen({
    super.key,
    required this.application,
    required this.service,
  });

  final Application application;
  final ApplicationService service;

  @override
  State<ApplicationDetailScreen> createState() =>
      _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  late Application _app;
  List<InterviewRound> _rounds = [];
  List<ChecklistItem> _checklist = [];
  final _checklistController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _app = widget.application;
    _load();
  }

  @override
  void dispose() {
    _checklistController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rounds = await widget.service.roundsFor(_app.id ?? -1);
    final items = await widget.service.checklistFor(_app.id ?? -1);
    if (!mounted) return;
    setState(() {
      _rounds = rounds;
      _checklist = items;
    });
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AddEditApplicationScreen(
          service: widget.service,
          existing: _app,
        ),
      ),
    );
    if (saved == true) {
      final fresh =
          await widget.service.applications.getById(_app.id ?? -1);
      if (fresh != null && mounted) {
        setState(() => _app = fresh);
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      'Delete ${_app.company} — ${_app.role}? This cannot be undone.',
    );
    if (!confirmed) return;
    await widget.service.deleteApplication(_app.id ?? -1);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _changeRoundOutcome(InterviewRound round) async {
    final picked = await showDialog<RoundOutcome>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${round.type.label} outcome'),
        children: RoundOutcome.values
            .map(
              (outcome) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(outcome),
                child: Text(outcome.label),
              ),
            )
            .toList(),
      ),
    );
    if (picked == null || picked == round.outcome) return;
    await widget.service.updateRound(round.copyWith(outcome: picked));
    await _load();
  }

  Future<void> _addRound() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AddRoundScreen(
          applicationId: _app.id ?? -1,
          service: widget.service,
        ),
      ),
    );
    if (created == true) _load();
  }

  Future<void> _addChecklistItem() async {
    final title = _checklistController.text.trim();
    if (title.isEmpty) return;
    await widget.service.addChecklistItem(
      ChecklistItem(
        applicationId: _app.id ?? -1,
        title: title,
        sortOrder: _checklist.length,
      ),
    );
    _checklistController.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final salary = salaryLabelFor(_app);
    final done = _checklist.where((item) => item.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_app.company),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: _edit,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: scheme.error),
            tooltip: 'Delete',
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _HeaderCard(app: _app, salary: salary),
          const SizedBox(height: 12),
          _DetailsCard(app: _app),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Interview rounds',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _addRound,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add round'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_rounds.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No rounds yet. Add the first one below.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ..._rounds.map(
                    (round) => RoundTile(
                      round: round,
                      onTap: () => _changeRoundOutcome(round),
                      onDelete: () async {
                        await widget.service.deleteRound(round.id ?? -1);
                        await _load();
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _addRound,
                      icon: const Icon(Icons.add),
                      label: const Text('Add interview round'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_app.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notes',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _app.notes,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Interview prep ($done/${_checklist.length} done)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrepTemplatePicker(
                    onAdd: (type) async {
                      await widget.service.addPrepTemplate(
                        _app.id ?? -1,
                        type,
                      );
                      await _load();
                    },
                  ),
                  if (_checklist.isNotEmpty) const SizedBox(height: 8),
                  ..._checklist.map(
                    (item) => ChecklistTile(
                      item: item,
                      onToggle: () async {
                        await widget.service.toggleChecklistItem(item);
                        await _load();
                      },
                      onDelete: () async {
                        await widget.service.deleteChecklistItem(item.id ?? -1);
                        await _load();
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _checklistController,
                          decoration: const InputDecoration(
                            labelText: 'Add a prep task',
                          ),
                          onSubmitted: (_) => _addChecklistItem(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.add),
                        tooltip: 'Add prep task',
                        onPressed: _addChecklistItem,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit Application'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _delete,
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: scheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.app, required this.salary});

  final Application app;
  final String salary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: isDark ? scheme.primaryContainer : AppTheme.seed,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    StringUtils.initials(app.company),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              app.company,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: app.status, small: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.role,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${app.jobType.label} · ${app.displayLocation}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _BentoCell(
                    label: 'Applied',
                    value: ApplicationAge.label(app),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BentoCell(
                    label: salary.isNotEmpty ? 'Compensation' : 'Date applied',
                    value: salary.isNotEmpty
                        ? salary
                        : Formatters.date(app.dateApplied),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BentoCell(
                    label: 'Source',
                    value: app.source.label,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BentoCell extends StatelessWidget {
  const _BentoCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.app});

  final Application app;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: const Text('Deadline'),
            subtitle: Text(
              app.deadline == null
                  ? 'No deadline set'
                  : Formatters.relativeDay(app.deadline!),
            ),
          ),
          if (app.followUpDate != null) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.reply_outlined),
              title: const Text('Follow up'),
              subtitle: Text(Formatters.date(app.followUpDate)),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(
              app.contactName.isEmpty ? 'No contact saved' : app.contactName,
            ),
            subtitle: app.contactEmail.isNotEmpty
                ? Text(app.contactEmail)
                : null,
          ),
          if (app.resumeVersion.isNotEmpty) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Resume version'),
              subtitle: Text(app.resumeVersion),
            ),
          ],
          if (app.hasJobUrl) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Open job posting'),
              subtitle: Text(
                app.jobUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => LinkService.openUrl(app.jobUrl),
            ),
          ],
        ],
      ),
    );
  }
}
