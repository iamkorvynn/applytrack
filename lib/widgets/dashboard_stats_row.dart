import 'package:material_ui/material_ui.dart';

import '../models/app_stats.dart';
import '../models/application_status.dart';
import '../theme/app_theme.dart';
import 'stat_card.dart';

/// Four headline numbers in a compact 4-column pipeline strip on the dashboard.
class DashboardStatsRow extends StatelessWidget {
  const DashboardStatsRow({super.key, required this.stats});

  final AppStats stats;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final appliedColor =
        AppStatusColors.forStatus(ApplicationStatus.applied, brightness).dot;
    final interviewColor =
        AppStatusColors.forStatus(ApplicationStatus.interview, brightness).dot;
    final offerColor =
        AppStatusColors.forStatus(ApplicationStatus.offer, brightness).dot;
    final weekColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              label: 'Applied',
              value: '${stats.total}',
              icon: Icons.send,
              accentColor: appliedColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatCard(
              label: 'Interviews',
              value: '${stats.interviews}',
              icon: Icons.people,
              accentColor: interviewColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatCard(
              label: 'Offers',
              value: '${stats.offers}',
              icon: Icons.emoji_events,
              accentColor: offerColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatCard(
              label: 'This week',
              value: '${stats.appliedThisWeek}',
              icon: Icons.calendar_today,
              accentColor: weekColor,
            ),
          ),
        ],
      ),
    );
  }
}
