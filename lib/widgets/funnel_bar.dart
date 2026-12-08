import 'package:material_ui/material_ui.dart';

import '../models/application_status.dart';
import '../theme/app_theme.dart';

/// One horizontal bar of the pipeline funnel / status breakdown.
class FunnelBar extends StatelessWidget {
  const FunnelBar({
    super.key,
    required this.status,
    required this.count,
    required this.total,
  });

  final ApplicationStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppStatusColors.forStatus(status, theme.brightness);
    final fraction = total == 0 ? 0.0 : count / total;
    final pct = total == 0 ? 0 : (fraction * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: palette.dot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  status.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                '$count',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                ' ($pct%)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: fraction,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: palette.dot,
            backgroundColor: scheme.surfaceContainer,
          ),
        ],
      ),
    );
  }
}
