import 'package:flutter/material.dart';
import 'service/goal_service.dart';
import 'service/reminder_service.dart';
import 'service/task_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/goals_screen.dart';

void main() => runApp(const ReabDayApp());

class ReabDayApp extends StatefulWidget {
  const ReabDayApp({super.key});
  @override
  State<ReabDayApp> createState() => _ReabDayAppState();
}

class _ReabDayAppState extends State<ReabDayApp> {
  final reminders = ReminderService();
  late final goals = GoalService(reminderService: reminders);
  late final tasks = TaskService(goals, reminders);
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.black, scaffoldBackgroundColor: const Color(0xFFF5F6F7)),
      home: Scaffold(
        body: SafeArea(
          child: tab == 0
              ? HomeScreen(goals: goals, tasks: tasks)
              : GoalsScreen(goals: goals, tasks: tasks),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.grid_view), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.flag), label: 'Goals'),
          ],
        ),
      ),
    );
  }
}
