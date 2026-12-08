import 'package:material_ui/material_ui.dart';

import '../models/app_stats.dart';
import '../utils/formatters.dart';

/// Bar chart of applications per week, matching the Stitch rounded-bar design.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.weeks});

  final List<WeeklyCount> weeks;

  @override
  Widget build(BuildContext context) {
    if (weeks.isEmpty) {
      return const Text('No applications yet.');
    }
    var max = 0;
    for (final week in weeks) {
      if (week.count > max) max = week.count;
    }
    if (max == 0) return const Text('No applications yet.');

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastIndex = weeks.length - 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < weeks.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _WeekBar(
                week: weeks[i],
                max: max,
                isLatest: i == lastIndex,
                scheme: scheme,
                textTheme: theme.textTheme,
              ),
            ),
          ),
      ],
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.week,
    required this.max,
    required this.isLatest,
    required this.scheme,
    required this.textTheme,
  });

  final WeeklyCount week;
  final int max;
  final bool isLatest;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final ratio = max == 0 ? 0.0 : week.count / max;
    final height = 12.0 + ratio * 84.0;
    final barColor = isLatest
        ? scheme.primary
        : scheme.primary.withValues(alpha: 0.25 + ratio * 0.55);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${week.count}',
          style: textTheme.labelSmall?.copyWith(
            fontWeight: isLatest ? FontWeight.w700 : FontWeight.w600,
            color: isLatest ? scheme.primary : scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 32),
          height: height,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          Formatters.shortDate(week.weekStart),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: isLatest ? FontWeight.w700 : FontWeight.w500,
            color: isLatest ? scheme.onSurface : scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
