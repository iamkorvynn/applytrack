import 'package:material_ui/material_ui.dart';

import '../data/settings_store.dart';
import '../models/application.dart';
import '../services/application_service.dart';
import '../services/csv_export_service.dart';
import '../utils/constants.dart';
import '../utils/csv_builder.dart';
import '../utils/reminder_lead_options.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/settings_section.dart';

/// Theme, reminders, CSV export, data reset, and app info.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.applications,
    required this.themeMode,
    required this.onThemeChanged,
    required this.settings,
    required this.service,
  });

  final List<Application> applications;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final SettingsStore settings;
  final ApplicationService service;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  var _exporting = false;
  String? _exportPath;
  late int _leadDays;

  @override
  void initState() {
    super.initState();
    _leadDays = widget.settings.reminderLeadDays;
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final path = await CsvExportService().export(widget.applications);
      if (!mounted) return;
      setState(() {
        _exportPath = path;
        _exporting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CSV exported')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _exporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export failed')),
      );
    }
  }

  Future<void> _setLeadDays(int days) async {
    await widget.settings.setReminderLeadDays(days);
    if (!mounted) return;
    setState(() => _leadDays = days);
  }

  Widget _iconBadge(
    BuildContext context,
    IconData icon, {
    bool destructive = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: destructive
            ? scheme.errorContainer.withValues(alpha: 0.75)
            : scheme.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 20,
        color: destructive ? scheme.error : scheme.onSecondaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDarkSwitch = widget.themeMode == ThemeMode.dark;
    final remindersEnabled = _leadDays > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsSection(
            title: 'Appearance',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _iconBadge(context, Icons.dark_mode_outlined),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dark Mode',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Choose theme preference',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isDarkSwitch,
                          onChanged: (enabled) {
                            widget.onThemeChanged(
                              enabled ? ThemeMode.dark : ThemeMode.light,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _ThemeModePill(
                          label: 'System',
                          selected: widget.themeMode == ThemeMode.system,
                          onTap: () => widget.onThemeChanged(ThemeMode.system),
                        ),
                        const SizedBox(width: 8),
                        _ThemeModePill(
                          label: 'Light',
                          selected: widget.themeMode == ThemeMode.light,
                          onTap: () => widget.onThemeChanged(ThemeMode.light),
                        ),
                        const SizedBox(width: 8),
                        _ThemeModePill(
                          label: 'Dark',
                          selected: widget.themeMode == ThemeMode.dark,
                          onTap: () => widget.onThemeChanged(ThemeMode.dark),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SettingsSection(
            title: 'Reminders',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _iconBadge(context, Icons.notifications_outlined),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Deadline Reminders',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Get notified before upcoming deadlines',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: remindersEnabled,
                          onChanged: (enabled) {
                            _setLeadDays(
                              enabled
                                  ? AppConstants.defaultReminderLeadDays
                                  : 0,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: ValueKey(_leadDays),
                      initialValue: _leadDays,
                      decoration: const InputDecoration(
                        labelText: 'Remind me before a deadline',
                      ),
                      items: ReminderLeadOptions.options
                          .map(
                            (days) => DropdownMenuItem(
                              value: days,
                              child: Text(ReminderLeadOptions.label(days)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) _setLeadDays(value);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          SettingsSection(
            title: 'Data',
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: _iconBadge(context, Icons.download_outlined),
                title: const Text(
                  'Export as CSV',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(CsvBuilder.summary(widget.applications)),
                trailing: _exporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: widget.applications.isEmpty ? null : _export,
              ),
              if (_exportPath != null)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: _iconBadge(context, Icons.folder_outlined),
                  title: const Text(
                    'Saved to',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(_exportPath!),
                ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: _iconBadge(
                  context,
                  Icons.delete_outline,
                  destructive: true,
                ),
                title: Text(
                  'Clear all data',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: scheme.error,
                  ),
                ),
                subtitle: const Text(
                  'Delete every application, round and checklist item.',
                ),
                onTap: () async {
                  final confirmed = await ConfirmDeleteDialog.show(
                    context,
                    'Delete all ${widget.applications.length} '
                    'application(s)? This cannot be undone.',
                  );
                  if (!confirmed) return;
                  await widget.service.clearAllData();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All data cleared')),
                  );
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: _iconBadge(context, Icons.storage_outlined),
                title: const Text(
                  'Storage',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${widget.applications.length} application(s) stored '
                  'on this device only.',
                ),
              ),
            ],
          ),
          SettingsSection(
            title: 'About',
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: _iconBadge(context, Icons.info_outline),
                title: const Text(
                  'ApplyTrack 1.1.0',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Local-first job and internship tracker. '
                  'No account, no server, no demo data.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeModePill extends StatelessWidget {
  const _ThemeModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? scheme.secondaryContainer
                : scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
