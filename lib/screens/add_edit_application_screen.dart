import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/application_status.dart';
import '../models/job_type.dart';
import '../models/salary_period.dart';
import '../models/source.dart';
import '../models/work_mode.dart';
import '../services/application_service.dart';
import '../services/duplicate_detector.dart';
import '../utils/money.dart';
import '../utils/validators.dart';
import '../widgets/date_picker_field.dart';
import '../widgets/status_picker.dart';

/// Form to add a new application or edit an existing one.
class AddEditApplicationScreen extends StatefulWidget {
  const AddEditApplicationScreen({
    super.key,
    required this.service,
    this.existing,
    this.allApplications = const [],
  });

  final ApplicationService service;
  final Application? existing;
  final List<Application> allApplications;

  @override
  State<AddEditApplicationScreen> createState() =>
      _AddEditApplicationScreenState();
}

class _AddEditApplicationScreenState extends State<AddEditApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _city;
  late final TextEditingController _salaryMin;
  late final TextEditingController _salaryMax;
  late final TextEditingController _jobUrl;
  late final TextEditingController _contactName;
  late final TextEditingController _contactEmail;
  late final TextEditingController _resumeVersion;
  late final TextEditingController _notes;

  var _jobType = JobType.fullTime;
  var _workMode = WorkMode.onsite;
  var _salaryPeriod = SalaryPeriod.monthly;
  var _source = ApplicationSource.other;
  var _status = ApplicationStatus.wishlist;
  DateTime? _dateApplied;
  DateTime? _deadline;
  DateTime? _followUpDate;
  var _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _company = TextEditingController(text: existing?.company ?? '');
    _role = TextEditingController(text: existing?.role ?? '');
    _city = TextEditingController(text: existing?.city ?? '');
    _salaryMin = TextEditingController(
      text: existing == null || existing.salaryMin <= 0
          ? ''
          : '${existing.salaryMin}',
    );
    _salaryMax = TextEditingController(
      text: existing == null || existing.salaryMax <= 0
          ? ''
          : '${existing.salaryMax}',
    );
    _jobUrl = TextEditingController(text: existing?.jobUrl ?? '');
    _contactName = TextEditingController(text: existing?.contactName ?? '');
    _contactEmail = TextEditingController(text: existing?.contactEmail ?? '');
    _resumeVersion =
        TextEditingController(text: existing?.resumeVersion ?? '');
    _notes = TextEditingController(text: existing?.notes ?? '');
    if (existing != null) {
      _jobType = existing.jobType;
      _workMode = existing.workMode;
      _salaryPeriod = existing.salaryPeriod;
      _source = existing.source;
      _status = existing.status;
      _dateApplied = existing.dateApplied;
      _deadline = existing.deadline;
      _followUpDate = existing.followUpDate;
    }
  }

  @override
  void dispose() {
    _company.dispose();
    _role.dispose();
    _city.dispose();
    _salaryMin.dispose();
    _salaryMax.dispose();
    _jobUrl.dispose();
    _contactName.dispose();
    _contactEmail.dispose();
    _resumeVersion.dispose();
    _notes.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _labeledField({
    required String label,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _dropdown<T>(
    String label,
    T value,
    List<T> values,
    String Function(T) labelOf,
    ValueChanged<T?> onChanged,
  ) {
    return _labeledField(
      label: label,
      child: DropdownButtonFormField<T>(
        key: ValueKey(value),
        initialValue: value,
        items: values
            .map(
              (item) => DropdownMenuItem(value: item, child: Text(labelOf(item))),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _save() async {
    // Scroll back to the top when required fields are missing so the user
    // immediately sees the validation error message.
    if (_company.text.trim().isEmpty || _role.text.trim().isEmpty) {
      _scrollController.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _formKey.currentState!.validate();
      });
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final salaryError =
        Validators.salaryRange(_salaryMin.text, _salaryMax.text);
    if (salaryError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(salaryError)),
      );
      return;
    }
    setState(() => _saving = true);
    final app = (widget.existing ?? Application(company: '', role: '')).copyWith(
      company: _company.text.trim(),
      role: _role.text.trim(),
      jobType: _jobType,
      workMode: _workMode,
      city: _city.text.trim(),
      salaryMin: Money.parseRupees(_salaryMin.text) ?? 0,
      salaryMax: Money.parseRupees(_salaryMax.text) ?? 0,
      salaryPeriod: _salaryPeriod,
      jobUrl: _jobUrl.text.trim(),
      source: _source,
      dateApplied: _dateApplied,
      deadline: _deadline,
      status: _status,
      followUpDate: _followUpDate,
      contactName: _contactName.text.trim(),
      contactEmail: _contactEmail.text.trim(),
      resumeVersion: _resumeVersion.text.trim(),
      notes: _notes.text.trim(),
    );
    final duplicates = DuplicateDetector.findDuplicates(
      widget.allApplications,
      app,
    );
    if (duplicates.isNotEmpty && mounted) {
      final goAhead = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Possible duplicate'),
          content: Text(
            'You already track ${duplicates.first.company} — '
            '${duplicates.first.role} (${duplicates.first.status.label}). '
            'Save anyway?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save anyway'),
            ),
          ],
        ),
      );
      if (goAhead != true) {
        setState(() => _saving = false);
        return;
      }
    }
    if (_isEdit) {
      await widget.service.updateApplication(app);
    } else {
      await widget.service.createApplication(app);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit application' : 'Add application'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _labeledField(
                        label: 'Company *',
                        child: TextFormField(
                          controller: _company,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Stripe',
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: Validators.company,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Role *',
                        child: TextFormField(
                          controller: _role,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Software Engineer',
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: Validators.role,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _dropdown<JobType>(
                              'Type',
                              _jobType,
                              JobType.values,
                              (value) => value.label,
                              (value) {
                                if (value != null) {
                                  setState(() => _jobType = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _dropdown<WorkMode>(
                              'Work mode',
                              _workMode,
                              WorkMode.values,
                              (value) => value.label,
                              (value) {
                                if (value != null) {
                                  setState(() => _workMode = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'City',
                        child: TextFormField(
                          controller: _city,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Bengaluru',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          textCapitalization: TextCapitalization.words,
                        ),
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
                      StatusPicker(
                        value: _status,
                        onChanged: (value) {
                          if (value != null) setState(() => _status = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      DatePickerField(
                        label: 'Date applied',
                        value: _dateApplied,
                        onPick: (value) => setState(() => _dateApplied = value),
                      ),
                      const SizedBox(height: 12),
                      DatePickerField(
                        label: 'Application deadline',
                        value: _deadline,
                        onPick: (value) => setState(() => _deadline = value),
                      ),
                      const SizedBox(height: 12),
                      DatePickerField(
                        label: 'Follow-up date',
                        value: _followUpDate,
                        onPick: (value) =>
                            setState(() => _followUpDate = value),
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
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _labeledField(
                              label: 'Min salary (Rs.)',
                              child: TextFormField(
                                controller: _salaryMin,
                                decoration: const InputDecoration(
                                  hintText: '0',
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _labeledField(
                              label: 'Max salary (Rs.)',
                              child: TextFormField(
                                controller: _salaryMax,
                                decoration: const InputDecoration(
                                  hintText: '0',
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _dropdown<SalaryPeriod>(
                              'Salary period',
                              _salaryPeriod,
                              SalaryPeriod.values,
                              (value) => value.label,
                              (value) {
                                if (value != null) {
                                  setState(() => _salaryPeriod = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _dropdown<ApplicationSource>(
                              'Found via',
                              _source,
                              ApplicationSource.values,
                              (value) => value.label,
                              (value) {
                                if (value != null) {
                                  setState(() => _source = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Job link',
                        child: TextFormField(
                          controller: _jobUrl,
                          decoration: const InputDecoration(
                            hintText: 'https://...',
                            prefixIcon: Icon(Icons.link),
                          ),
                          keyboardType: TextInputType.url,
                          validator: Validators.jobUrl,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Contact person',
                        child: TextFormField(
                          controller: _contactName,
                          decoration: const InputDecoration(
                            hintText: 'Recruiter or hiring manager',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Contact email',
                        child: TextFormField(
                          controller: _contactEmail,
                          decoration: const InputDecoration(
                            hintText: 'name@company.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Resume version used',
                        child: TextFormField(
                          controller: _resumeVersion,
                          decoration: const InputDecoration(
                            hintText: 'e.g. resume-v3.pdf',
                            prefixIcon: Icon(Icons.description_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _labeledField(
                        label: 'Notes',
                        child: TextFormField(
                          controller: _notes,
                          decoration: const InputDecoration(
                            hintText:
                                'Add referral details, salary range, or prep notes...',
                            alignLabelWithHint: true,
                          ),
                          maxLines: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
            label: Text(_isEdit ? 'Save changes' : 'Save application'),
          ),
        ),
      ),
    );
  }
}
