import 'package:flutter/material.dart';

import '../../service/goal_service.dart';
import '../../service/task_service.dart';


class ScheduleScreen extends StatelessWidget {
  final GoalService goals;
  final TaskService tasks;
  const ScheduleScreen({super.key, required this.goals, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final List<(DateTime, String, String)> items = [];

    for (final goal in goals.goals) {
      if (goal.deadline != null) {
        items.add((goal.deadline!, goal.title, 'Goal'));
      }
    }
    for (final task in tasks.tasks) {
      if (task.deadline != null && !task.isDone) {
        items.add((task.deadline!, task.title, 'Task'));
      }
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: items.isEmpty
          ? const Center(child: Text('Nothing scheduled yet.'))
          : ListView(
              children: [
                for (final (date, title, type) in items)
                  ListTile(
                    leading: const Icon(Icons.event),
                    title: Text(title),
                    subtitle: Text(
                      '$type - ${date.toString().substring(0, 16)}',
                    ),
                  ),
              ],
            ),
    );
  }
}