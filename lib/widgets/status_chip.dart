import 'package:material_ui/material_ui.dart';

import '../models/application_status.dart';
import '../theme/app_theme.dart';

/// Semantic pill badge showing the pipeline stage.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.small = false});

  final ApplicationStatus status;
  final bool small;

  static Color colorFor(ApplicationStatus status, ColorScheme scheme) {
    return AppStatusColors.forStatus(status, scheme.brightness).background;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = AppStatusColors.forStatus(status, brightness);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 12,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: small ? 6 : 7,
            height: small ? 6 : 7,
            decoration: BoxDecoration(
              color: palette.dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              fontSize: small ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: palette.foreground,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
