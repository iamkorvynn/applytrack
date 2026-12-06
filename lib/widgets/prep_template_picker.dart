import 'package:material_ui/material_ui.dart';

import '../models/interview_round.dart';
import '../services/prep_templates.dart';

/// Pill chips to add default prep tasks for a round type.
class PrepTemplatePicker extends StatelessWidget {
  const PrepTemplatePicker({
    super.key,
    required this.onAdd,
  });

  final ValueChanged<RoundType> onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: RoundType.values.map((type) {
        final count = PrepTemplates.titlesFor(type).length;
        return ActionChip(
          label: Text(
            '${type.label} prep ($count)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: scheme.onSecondaryContainer,
            ),
          ),
          backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.6),
          side: BorderSide.none,
          shape: const StadiumBorder(),
          onPressed: () => onAdd(type),
        );
      }).toList(),
    );
  }
}
