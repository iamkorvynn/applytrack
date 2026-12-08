import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/app_stats.dart';
import '../models/application.dart';
import '../models/application_status.dart';
import '../models/interview_round.dart';
import '../models/source.dart';
import '../services/application_streak.dart';
import '../services/response_time.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/funnel_bar.dart';
import '../widgets/salary_insights_card.dart';
import '../widgets/weekly_bar_chart.dart';

/// Response-rate ring, weekly chart, status breakdown, outcome donut, sources.
class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.applications,
    this.rounds = const [],
  });

  final List<Application> applications;
  final List<InterviewRound> rounds;

  String _responseTimeText() {
    final average =
        ResponseTime.averageDaysToFirstRound(applications, rounds);
    if (average == null) {
      return 'No interview rounds scheduled yet, so there is no '
          'response time to show.';
    }
    return 'On average, ${average.toStringAsFixed(1)} days from '
        'applying to the first interview.';
  }

  List<ApplicationStatus> _breakdownStatuses(AppStats stats) {
    const preferred = [
      ApplicationStatus.applied,
      ApplicationStatus.assessment,
      ApplicationStatus.interview,
      ApplicationStatus.offer,
      ApplicationStatus.rejected,
      ApplicationStatus.wishlist,
      ApplicationStatus.withdrawn,
    ];
    return preferred.where((status) {
      if (status == ApplicationStatus.applied ||
          status == ApplicationStatus.interview ||
          status == ApplicationStatus.offer ||
          status == ApplicationStatus.rejected) {
        return true;
      }
      return stats.countFor(status) > 0;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return const EmptyState(
        icon: Icons.bar_chart,
        title: 'No stats yet',
        message: 'Stats appear once you add applications and move them '
            'through the pipeline.',
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final stats = StatsService.compute(applications);
    final rate = (stats.responseRate * 100).round();
    final statuses = _breakdownStatuses(stats);

    final rejectedCount = stats.countFor(ApplicationStatus.rejected) +
        stats.countFor(ApplicationStatus.withdrawn);
    final offerCount = stats.offers;
    final inProgressCount = math.max(0, stats.total - offerCount - rejectedCount);

    final currentStreak = ApplicationStreak.currentStreak(applications);
    final longestStreak = ApplicationStreak.longestStreak(applications);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stats',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Application insights & trends',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _ResponseRateCard(
          rate: rate,
          total: stats.total,
          interviews: stats.interviews,
          offers: stats.offers,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Applications per week',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Last ${stats.weeklyCounts.length} weeks activity',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppStatusColors.forStatus(
                          ApplicationStatus.offer,
                          brightness,
                        ).background,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${stats.appliedThisWeek} this week',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppStatusColors.forStatus(
                            ApplicationStatus.offer,
                            brightness,
                          ).foreground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WeeklyBarChart(weeks: stats.weeklyCounts),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pipeline funnel',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${stats.total} total',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...statuses.map(
                  (status) => FunnelBar(
                    status: status,
                    count: stats.countFor(status),
                    total: stats.total,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _OutcomeDistributionCard(
          total: stats.total,
          inProgress: inProgressCount,
          offers: offerCount,
          rejected: rejectedCount,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Application streak',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Current streak: $currentStreak day(s). '
                  'Longest streak: $longestStreak day(s).',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Divider(height: 24),
                Text(
                  'Speed to first interview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _responseTimeText(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            'Salary insights',
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SalaryInsightsCard(applications: applications),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top sources',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...stats.topSources.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer
                                .withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.public,
                            size: 18,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.source.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${entry.count}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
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
        ],
      ),
    );
  }
}

class _ResponseRateCard extends StatelessWidget {
  const _ResponseRateCard({
    required this.rate,
    required this.total,
    required this.interviews,
    required this.offers,
  });

  final int rate;
  final int total;
  final int interviews;
  final int offers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 110,
                  height: 110,
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: (rate.clamp(0, 100)) / 100.0,
                      trackColor: scheme.surfaceContainer,
                      progressColor: scheme.primary,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$rate%',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            'Response rate',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _StatMiniRow(
                        icon: Icons.send_outlined,
                        label: 'Total Applied',
                        value: '$total',
                      ),
                      const SizedBox(height: 8),
                      _StatMiniRow(
                        icon: Icons.groups_outlined,
                        label: 'Interviews',
                        value: '$interviews',
                      ),
                      const SizedBox(height: 8),
                      _StatMiniRow(
                        icon: Icons.emoji_events_outlined,
                        label: 'Offers',
                        value: '$offers',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '$rate% of applications moved past the Applied stage. '
              '$interviews reached interview, $offers became offers.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMiniRow extends StatelessWidget {
  const _StatMiniRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _OutcomeDistributionCard extends StatelessWidget {
  const _OutcomeDistributionCard({
    required this.total,
    required this.inProgress,
    required this.offers,
    required this.rejected,
  });

  final int total;
  final int inProgress;
  final int offers;
  final int rejected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;

    final amberColor =
        AppStatusColors.forStatus(ApplicationStatus.interview, brightness).dot;
    final greenColor =
        AppStatusColors.forStatus(ApplicationStatus.offer, brightness).dot;
    final redColor =
        AppStatusColors.forStatus(ApplicationStatus.rejected, brightness).dot;

    int pct(int value) => total == 0 ? 0 : ((value / total) * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Outcome Distribution',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Current pipeline split',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: CustomPaint(
                    painter: _DonutPainter(
                      segments: [
                        _DonutSegment(value: inProgress, color: amberColor),
                        _DonutSegment(value: offers, color: greenColor),
                        _DonutSegment(value: rejected, color: redColor),
                      ],
                      trackColor: scheme.surfaceContainer,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            'Total',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      _LegendRow(
                        color: amberColor,
                        label: 'In Progress',
                        percent: '${pct(inProgress)}%',
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: greenColor,
                        label: 'Offer',
                        percent: '${pct(offers)}%',
                      ),
                      const SizedBox(height: 10),
                      _LegendRow(
                        color: redColor,
                        label: 'Rejected',
                        percent: '${pct(rejected)}%',
                      ),
                    ],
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

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.percent,
  });

  final Color color;
  final String label;
  final String percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          percent,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final arcPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
}

class _DonutSegment {
  const _DonutSegment({required this.value, required this.color});

  final int value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments, required this.trackColor});

  final List<_DonutSegment> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 15.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final total = segments.fold<int>(0, (sum, s) => sum + s.value);
    if (total == 0) {
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawCircle(center, radius, trackPaint);
      return;
    }

    var startAngle = -math.pi / 2;
    for (final segment in segments) {
      if (segment.value <= 0) continue;
      final sweep = 2 * math.pi * (segment.value / total);
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.segments != segments || old.trackColor != trackColor;
}
