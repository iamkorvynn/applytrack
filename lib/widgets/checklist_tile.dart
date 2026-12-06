import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';

/// One prep task with a Material 3 checkbox and delete action.
class ChecklistTile extends StatelessWidget {
  const ChecklistTile({
    super.key,
    required this.item,
    this.onToggle,
    this.onDelete,
  });

  final ChecklistItem item;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: item.isDone,
      onChanged: onToggle == null ? null : (_) => onToggle!(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.title,
        style: TextStyle(
          fontSize: 14,
          decoration: item.isDone ? TextDecoration.lineThrough : null,
          color: item.isDone ? scheme.onSurfaceVariant : scheme.onSurface,
        ),
      ),
      secondary: onDelete == null
          ? null
          : IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              onPressed: onDelete,
            ),
    );
  }
}
