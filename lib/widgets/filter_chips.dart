import 'package:material_ui/material_ui.dart';

import '../models/application_status.dart';
import '../theme/app_theme.dart';

/// Pill filter chips for All + each pipeline status.
class StatusFilterChips extends StatelessWidget {
  const StatusFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<ApplicationStatus> selected;
  final ValueChanged<Set<ApplicationStatus>> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final allSelected = selected.isEmpty;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            selected: allSelected,
            scheme: scheme,
            onTap: () => onChanged({}),
          ),
          ...ApplicationStatus.values.map((status) {
            final isSelected = selected.contains(status);
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FilterPill(
                label: status.label,
                selected: isSelected,
                scheme: scheme,
                dotColor: AppStatusColors.forStatus(
                  status,
                  Theme.of(context).brightness,
                ).dot,
                onTap: () {
                  final next = Set<ApplicationStatus>.from(selected);
                  if (isSelected) {
                    next.remove(status);
                  } else {
                    next.add(status);
                  }
                  onChanged(next);
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.scheme,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? scheme.primary
              : scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null && !selected) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
