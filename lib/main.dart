import 'package:flutter/material.dart';

import 'service/goal_service.dart';
import 'service/reminder_service.dart';
import 'service/task_service.dart';
import 'ui/screens/goals_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/schedule_screen.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/theme/app_theme.dart';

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
  bool started = false;
  int tab = 0;

  Widget currentScreen() {
    if (tab == 1) return GoalsScreen(goals: goals, tasks: tasks);
    if (tab == 2) return ScheduleScreen(goals: goals, tasks: tasks);
    return HomeScreen(goals: goals, tasks: tasks);
  }

  Widget mainPage() {
    return Scaffold(
      body: SafeArea(child: currentScreen()),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.flag), label: 'Goals'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: started
          ? mainPage()
          : SplashScreen(onStart: () => setState(() => started = true)),
    );
  }
}