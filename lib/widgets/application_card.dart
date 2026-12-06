import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/string_utils.dart';
import 'salary_text.dart';
import 'status_chip.dart';

/// One application card in a list. Tap opens the detail screen.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    this.onTap,
  });

  final Application application;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppStatusColors.forStatus(
      application.status,
      theme.brightness,
    );
    final overdue = application.isDeadlineOverdue();
    final appliedDate = application.dateApplied;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: palette.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        StringUtils.initials(application.company),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: palette.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  application.company,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusChip(status: application.status, small: true),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            application.role,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            application.displayLocation,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (appliedDate != null ||
                    application.deadline != null ||
                    application.hasSalary) ...[
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (appliedDate != null)
                        Text(
                          'Applied ${Formatters.shortDate(appliedDate)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      else if (application.hasSalary)
                        Flexible(
                          child: SalaryText(application: application),
                        ),
                      const Spacer(),
                      if (application.deadline != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              overdue ? Icons.warning_amber_rounded : Icons.schedule,
                              size: 14,
                              color: overdue ? scheme.error : scheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              overdue
                                  ? 'Deadline was ${Formatters.relativeDay(application.deadline!)}'
                                  : 'Deadline ${Formatters.relativeDay(application.deadline!)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: overdue ? scheme.error : scheme.primary,
                                fontWeight:
                                    overdue ? FontWeight.w700 : FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      else if (appliedDate != null && application.hasSalary)
                        Flexible(
                          child: SalaryText(application: application),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
