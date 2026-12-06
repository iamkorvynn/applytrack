import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Deadline card row with date block, company, role, and urgency badge.
class DeadlineRow extends StatelessWidget {
  const DeadlineRow({
    super.key,
    required this.application,
    this.onTap,
  });

  final Application application;
  final VoidCallback? onTap;

  static final DateFormat _monthFmt = DateFormat('MMM');

  AppStatusPalette _urgencyPalette(Brightness brightness) {
    final days = application.daysUntilDeadline();
    if (days == null) {
      return AppStatusColors.later(brightness);
    }
    if (days <= 3) {
      return AppStatusColors.urgent(brightness);
    }
    if (days <= 10) {
      return AppStatusColors.soon(brightness);
    }
    return AppStatusColors.later(brightness);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final deadline = application.deadline;
    final overdue = application.isDeadlineOverdue();
    final palette = _urgencyPalette(theme.brightness);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 4, color: palette.dot),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: deadline == null
                                ? scheme.surfaceContainerHigh
                                : palette.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: deadline == null
                              ? Icon(
                                  Icons.event_note,
                                  color: scheme.onSurfaceVariant,
                                  size: 20,
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _monthFmt.format(deadline).toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: palette.foreground,
                                        height: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${deadline.day}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: palette.foreground,
                                        height: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                application.company,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                application.role,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: deadline == null
                                ? scheme.surfaceContainerHigh
                                : palette.background,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (overdue) ...[
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 14,
                                  color: palette.foreground,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                deadline == null
                                    ? 'No deadline'
                                    : Formatters.relativeDay(deadline),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: deadline == null
                                      ? scheme.onSurfaceVariant
                                      : palette.foreground,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
