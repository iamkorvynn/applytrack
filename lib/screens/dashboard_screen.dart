import 'package:material_ui/material_ui.dart';

import '../models/application.dart';
import '../models/interview_round.dart';
import '../services/deadline_service.dart';
import '../services/follow_up_helper.dart';
import '../services/stats_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/dashboard_deadline_preview.dart';
import '../widgets/dashboard_recent_list.dart';
import '../widgets/dashboard_stats_row.dart';
import '../widgets/empty_state.dart';
import '../widgets/follow_up_preview.dart';
import '../widgets/next_interview_card.dart';

/// Overview: weekly summary hero banner, pipeline strip, deadlines, recent.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.applications,
    this.onOpen,
    this.onAdd,
    this.onSeeAllApplications,
    this.onSeeAllDeadlines,
    this.nextInterview,
    this.nextInterviewApp,
  });

  final List<Application> applications;
  final ValueChanged<Application>? onOpen;
  final VoidCallback? onAdd;
  final VoidCallback? onSeeAllApplications;
  final VoidCallback? onSeeAllDeadlines;
  final InterviewRound? nextInterview;
  final Application? nextInterviewApp;

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return EmptyState(
        icon: Icons.work_outline,
        title: 'No applications yet',
        message: 'Add your first real application to start tracking '
            'jobs and internships. Nothing here is demo data.',
        actionLabel: 'Add application',
        onAction: onAdd,
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = StatsService.compute(applications);
    final upcoming = DeadlineService.upcoming(applications);
    final followUps = FollowUpHelper.needingFollowUp(applications);
    final recent = List<Application>.from(applications)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatters.fullDate(DateTime.now()),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Welcome back',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        _WeeklySummaryBanner(
          interviewsCount: stats.interviews,
          deadlinesCount: upcoming.length,
          appliedThisWeek: stats.appliedThisWeek,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Application Pipeline',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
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
        ),
        DashboardStatsRow(stats: stats),
        if (nextInterview != null && nextInterviewApp != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: NextInterviewCard(
              round: nextInterview!,
              application: nextInterviewApp!,
              onTap: onOpen == null
                  ? null
                  : () => onOpen!(nextInterviewApp!),
            ),
          ),
        FollowUpPreview(applications: followUps, onOpen: onOpen),
        DashboardDeadlinePreview(
          upcoming: upcoming,
          onSeeAll: onSeeAllDeadlines,
          onOpen: onOpen,
        ),
        DashboardRecentList(
          applications: recent,
          onSeeAll: onSeeAllApplications,
          onOpen: onOpen,
        ),
      ],
    );
  }
}

class _WeeklySummaryBanner extends StatelessWidget {
  const _WeeklySummaryBanner({
    required this.interviewsCount,
    required this.deadlinesCount,
    required this.appliedThisWeek,
  });

  final int interviewsCount;
  final int deadlinesCount;
  final int appliedThisWeek;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bannerColor = isDark ? const Color(0xFF1B5E20) : AppTheme.seed;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bannerColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Color(0xFFA5D6A7),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'This week at a glance',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFC8E6C9),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have $interviewsCount active interview(s) and $deadlinesCount upcoming deadline(s).',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.trending_up,
                    color: Color(0xFFA5D6A7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(color: Colors.white.withValues(alpha: 0.16), height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _BannerTile(
                    label: 'Active interviews',
                    value: '$interviewsCount',
                    icon: Icons.groups_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BannerTile(
                    label: 'Deadlines',
                    value: '$deadlinesCount',
                    icon: Icons.schedule_outlined,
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

class _BannerTile extends StatelessWidget {
  const _BannerTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFC8E6C9),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: const Color(0xFFA5D6A7), size: 20),
        ],
      ),
    );
  }
}
