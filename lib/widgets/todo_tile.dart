// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/todo_model.dart';

class TodoTile extends StatelessWidget {
  final Todo todo;
  final VoidCallback onChanged;
  final VoidCallback onLongPress;
  final int index;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onChanged,
    required this.onLongPress,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = todo.isDone;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 🎨 Theme-aware colors
    final cardColor = isDone
        ? (isDark
              ? theme.colorScheme.surfaceBright
              : const Color(0xFFF1E6DA)) // light coffee
        : theme.cardColor;

    final textColor = isDone
        ? (isDark ? Colors.grey.shade400 : Colors.brown.shade400)
        : (isDark ? Colors.grey.shade100 : Colors.brown.shade800);

    final iconColor = isDark ? Colors.grey.shade300 : Colors.brown.shade600;

    return Opacity(
      opacity: isDone ? 0.85 : 1.0,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onChanged,
          onLongPress: onLongPress,
          child: ListTile(
            leading: Checkbox(
              value: isDone,
              onChanged: (_) => onChanged(),
              activeColor: theme.colorScheme.primary,
            ),
            title: Text(
              todo.title,
              style: TextStyle(
                fontSize: 17,
                letterSpacing: 0.3,
                decoration: isDone
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: textColor,
              ),
            ),
            trailing: ReorderableDragStartListener(
              index: index,
              child: Icon(Icons.drag_indicator, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}
