import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/application_status.dart';
import '../models/deadline_bucket.dart';
import '../services/deadline_service.dart';
import '../theme/app_theme.dart';
import '../widgets/deadline_row.dart';
import '../widgets/empty_state.dart';

/// Deadlines grouped: overdue, today, this week, later, no deadline.
class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({
    super.key,
    required this.applications,
    this.onOpen,
  });

  final List<Application> applications;
  final ValueChanged<Application>? onOpen;

  Color _dotColor(DeadlineBucket bucket, Brightness brightness, ColorScheme scheme) {
    switch (bucket) {
      case DeadlineBucket.overdue:
      case DeadlineBucket.today:
        return AppStatusColors.urgent(brightness).dot;
      case DeadlineBucket.thisWeek:
        return AppStatusColors.soon(brightness).dot;
      case DeadlineBucket.later:
        return AppStatusColors.later(brightness).dot;
      case DeadlineBucket.none:
        return scheme.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = DeadlineService.group(applications);
    final hasAny = grouped.values.any((list) => list.isNotEmpty);
    if (!hasAny) {
      return const EmptyState(
        icon: Icons.event_available,
        title: 'No deadlines',
        message: 'Add a deadline to an application and it will show up '
            'here, with a reminder before it closes.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final withDeadlineCount = applications
        .where((app) => app.deadline != null && !app.status.isTerminal)
        .length;

    final sections = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deadlines',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Stay ahead of upcoming dates',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: withDeadlineCount > 0
                          ? AppStatusColors.urgent(brightness).dot
                          : scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$withDeadlineCount upcoming',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];

    for (final bucket in DeadlineBucket.values) {
      final list = grouped[bucket]!;
      if (list.isEmpty) continue;
      final dotColor = _dotColor(bucket, brightness, scheme);
      sections.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${bucket.label} (${list.length})',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
      for (final app in list) {
        sections.add(
          DeadlineRow(
            application: app,
            onTap: onOpen == null ? null : () => onOpen!(app),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: sections,
    );
  }
}
