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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onChanged,
        onLongPress: onLongPress,
        child: ListTile(
          leading: Checkbox(value: todo.isDone, onChanged: (_) => onChanged()),
          title: Text(
            todo.title,
            style: TextStyle(
              fontSize: 17,
              decoration: todo.isDone ? TextDecoration.lineThrough : null,
            ),
          ),

          // ✅ THIS IS THE FIX
          trailing: ReorderableDragStartListener(
            index: index,
            child: const Icon(Icons.drag_handle),
          ),
        ),
      ),
    );
  }
}
