import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/application_status.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'section_header.dart';

/// Applications that need a follow-up nudge.
class FollowUpPreview extends StatelessWidget {
  const FollowUpPreview({
    super.key,
    required this.applications,
    this.onOpen,
  });

  final List<Application> applications;
  final ValueChanged<Application>? onOpen;

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppStatusColors.forStatus(
      ApplicationStatus.interview,
      theme.brightness,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Needs a follow-up'),
        ...applications.take(3).map(
              (app) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Card(
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.reply, color: palette.foreground),
                    ),
                    title: Text(
                      '${app.company} — ${app.role}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      app.followUpDate == null
                          ? 'Applied ${Formatters.date(app.dateApplied)}'
                          : 'Follow-up was ${Formatters.date(app.followUpDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: scheme.onSurfaceVariant,
                    ),
                    onTap: onOpen == null ? null : () => onOpen!(app),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
