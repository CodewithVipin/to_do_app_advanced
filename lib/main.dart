import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/screens/home_screen.dart';
import 'database/todo_database.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _resetTodosIfNewDay();
  runApp(const MyApp());
}

Future<void> _resetTodosIfNewDay() async {
  final db = await TodoDatabase.instance.database;
  final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

  await db.update(
    'todos',
    {'isDone': 0, 'date': today},
    where: 'date != ?',
    whereArgs: [today],
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme() => setState(() => isDark = !isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? darkTheme : lightTheme,
      home: HomeScreen(isDark: isDark, onToggleTheme: toggleTheme),
    );
  }
}
