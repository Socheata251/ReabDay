import 'package:flutter/material.dart';

import '../../service/goal_service.dart';
import '../../service/reminder_service.dart';
import '../../service/task_service.dart';

class ReminderScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;
  final ReminderService reminders;
  const ReminderScreen({
    super.key,
    required this.goals,
    required this.tasks,
    required this.reminders,
  });

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  // a reminder only keeps an id, so we look up the name
  String titleOf(String id) {
    for (final goal in widget.goals.goals) {
      if (goal.id == id) return goal.title;
    }
    for (final task in widget.tasks.tasks) {
      if (task.id == id) return task.title;
    }
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    // copy the list first, because the original cannot be sorted
    final list = [...widget.reminders.reminders];
    list.sort((a, b) => a.time.compareTo(b.time));

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      body: list.isEmpty
          ? const Center(child: Text('No reminders yet.'))
          : ListView(
              children: [
                for (final reminder in list)
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: Text(titleOf(reminder.taskId)),
                    subtitle: Text(reminder.time.toString().substring(0, 16)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(
                        () => widget.reminders.deleteReminder(reminder.id),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}