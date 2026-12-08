import 'package:material_ui/material_ui.dart';

import '../models/application_status.dart';
import '../theme/app_theme.dart';

/// Pill-selector to pick an application's pipeline stage.
class StatusPicker extends StatelessWidget {
  const StatusPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ApplicationStatus value;
  final ValueChanged<ApplicationStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ApplicationStatus.values.map((status) {
            final selected = status == value;
            final palette = AppStatusColors.forStatus(status, brightness);
            return Material(
              color: selected ? palette.background : scheme.surfaceContainerLow,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected
                      ? palette.dot
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: InkWell(
                onTap: () => onChanged(status),
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: palette.dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? palette.foreground
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
