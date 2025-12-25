// ignore_for_file: use_build_context_synchronously, deprecated_member_use, library_prefixes

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/utils/sound_helper.dart';

import '../database/todo_database.dart';
import '../models/todo_model.dart';
import '../widgets/todo_tile.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Todo? _lastDeletedTodo;

  Timer? _resetTimer;
  Duration _timeLeftNote = Duration.zero;

  List<Todo> todos = [];

  // ---------------- INIT / DISPOSE ----------------

  @override
  void initState() {
    super.initState();
    loadTodos();
    startDailyResetTimer();
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Widget buildEmptyMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.coffee_outlined,
              size: 80,
              color: Theme.of(context).primaryColor.withOpacity(0.6),
            ),
            const SizedBox(height: 20),
            Text(
              'Nothing brewing yet ☕',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your task list is empty.\nAdd something meaningful and enjoy your day.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- DAILY RESET ----------------

  void startDailyResetTimer() {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);

    _timeLeftNote = nextMidnight.difference(now);

    _resetTimer?.cancel();
    _resetTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      setState(() {
        _timeLeftNote -= const Duration(seconds: 1);
      });

      if (_timeLeftNote.inSeconds <= 0) {
        timer.cancel();
        await resetTodosForNewDay();
        startDailyResetTimer();
        await updateReminder();
      }
    });
  }

  Future<void> resetTodosForNewDay() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final db = await TodoDatabase.instance.database;

    await db.update('todos', {'isDone': 0, 'date': today});

    await loadTodos();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New day, fresh tasks ☕'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget buildResetCountdown() {
    final h = _timeLeftNote.inHours;
    final m = _timeLeftNote.inMinutes.remainder(60);
    final s = _timeLeftNote.inSeconds.remainder(60);

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        'Resets in ${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}',
        style: TextStyle(
          fontSize: 14,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    );
  }

  // ---------------- DATABASE ----------------

  Future<void> loadTodos() async {
    todos = await TodoDatabase.instance.getTodos();
    setState(() {});
  }

  void addTodo(String title) async {
    if (title.trim().isEmpty) return;

    final todo = Todo(
      title: title.trim(),
      isDone: false,
      position: todos.length,
      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    await TodoDatabase.instance.insertTodo(todo);
    loadTodos();
    await updateReminder();
  }

  Future<void> updateReminder() async {
    todos.any((t) => !t.isDone);
  }

  // ---------------- DELETE + UNDO ----------------

  Future<void> deleteWithUndo(Todo todo) async {
    _lastDeletedTodo = Todo(
      title: todo.title,
      isDone: todo.isDone,
      position: todos.length,
      date: todo.date,
    );

    await TodoDatabase.instance.deleteTodo(todo.id!);
    await loadTodos();
    await updateReminder();
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();

    final snackBar = SnackBar(
      content: const Text('Task deleted'),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () async {
          messenger.hideCurrentSnackBar(); // 🔑 dismiss immediately

          if (_lastDeletedTodo != null) {
            await TodoDatabase.instance.insertTodo(_lastDeletedTodo!);
            await loadTodos();
          }
        },
      ),
    );

    messenger.showSnackBar(snackBar);

    // 🔑 THIS LINE IS THE REAL FIX
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        messenger.hideCurrentSnackBar();
      }
    });
  }

  // ---------------- EDIT ----------------

  void showEditDialog(Todo todo) {
    final controller = TextEditingController(text: todo.title);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Task'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;

              todo.title = text;
              await TodoDatabase.instance.updateTodo(todo);

              Navigator.pop(context);
              setState(() {});
              await updateReminder();
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  // ---------------- ADD DIALOG ----------------

  void showAddDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Task'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () {
              addTodo(controller.text);
              Navigator.pop(context);
            },
            child: const Text('ADD'),
          ),
        ],
      ),
    );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Coffee Tasks ☕'),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [
          buildResetCountdown(),

          Expanded(
            child: todos.isNotEmpty
                ? ReorderableListView.builder(
                    itemCount: todos.length,

                    onReorder: (oldIndex, newIndex) async {
                      if (newIndex > oldIndex) newIndex--;

                      final item = todos.removeAt(oldIndex);
                      todos.insert(newIndex, item);

                      setState(() {});

                      for (int i = 0; i < todos.length; i++) {
                        todos[i].position = i;
                        await TodoDatabase.instance.updateTodo(todos[i]);
                      }
                    },

                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      return Dismissible(
                        key: ValueKey(todo.id),
                        direction: DismissDirection.horizontal,

                        confirmDismiss: (_) async {
                          deleteWithUndo(todo);
                          return false;
                        },

                        background: buildDeleteBg(Alignment.centerLeft),
                        secondaryBackground: buildDeleteBg(
                          Alignment.centerRight,
                        ),

                        child: TodoTile(
                          todo: todo,
                          index: index,

                          onChanged: () async {
                            final newValue = !todo.isDone;
                            todo.isDone = newValue;
                            await TodoDatabase.instance.updateTodo(todo);
                            setState(() {});
                            await updateReminder();

                            if (newValue) {
                              SoundHelper.playCheck();
                            }
                          },

                          onLongPress: () {
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                              ),
                              builder: (_) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.edit),
                                    title: const Text('Edit'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      showEditDialog(todo);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.delete),
                                    title: const Text('Delete'),
                                    onTap: () {
                                      Navigator.pop(context);
                                      deleteWithUndo(todo);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  )
                : buildEmptyMessage(),
          ),
        ],
      ),
    );
  }

  // ---------------- DELETE BACKGROUND ----------------

  Widget buildDeleteBg(Alignment alignment) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red.shade400,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}
