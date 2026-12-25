import 'package:flutter/material.dart';

import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../theme/app_theme.dart';

class ScheduleScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;
  const ScheduleScreen({super.key, required this.goals, required this.tasks});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  DateTime selected = DateTime.now();

  bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  // one day in the row at the top
  Widget dayBox(DateTime day) {
    final isSelected = sameDay(day, selected);
    final color = isSelected ? Colors.white : AppColors.darkPink;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selected = day),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                weekdays[day.weekday - 1],
                style: TextStyle(fontSize: 12, color: color),
              ),
              Text('${day.day}', style: TextStyle(fontSize: 18, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget eventCard(DateTime time, String title, String type) {
    final clock = time.toString().substring(11, 16);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 52, child: Text(clock)),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white)),
                  Text(type, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // collect the goals and tasks that end on the selected day
    final List<(DateTime, String, String)> items = [];
    for (final goal in widget.goals.goals) {
      final date = goal.deadline;
      if (date != null && sameDay(date, selected)) {
        items.add((date, goal.title, 'Goal'));
      }
    }
    for (final task in widget.tasks.tasks) {
      final date = task.deadline;
      if (date != null && !task.isDone && sameDay(date, selected)) {
        items.add((date, task.title, 'Task'));
      }
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));

    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  dayBox(DateTime(today.year, today.month, today.day + i)),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('Nothing due on this day.'))
                  : ListView(
                      children: [
                        for (final (time, title, type) in items)
                          eventCard(time, title, type),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}