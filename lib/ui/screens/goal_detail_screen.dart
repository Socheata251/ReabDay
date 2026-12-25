import 'package:flutter/material.dart';
import '../../model/goal.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../widgets/task_alerts.dart';
import '../widgets/task_grid.dart';
import 'goal_form_screen.dart';
import 'task_form_screen.dart';

class GoalDetailScreen extends StatefulWidget {
  final Goal goal;
  final GoalService goals;
  final TaskService tasks;
  const GoalDetailScreen({super.key, required this.goal, required this.goals, required this.tasks});

  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  void refresh() {
    if (mounted) setState(() {});
  }

  
  Future<void> openTaskForm([Task? task]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          goals: widget.goals,
          tasks: widget.tasks,
          existingTask: task,
          goalId: widget.goal.id,
        ),
      ),
    );
    refresh();
  }

  Future<void> editGoal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalFormScreen(goals: widget.goals, goal: widget.goal),
      ),
    );
    if (!mounted) return;
    // The goal may have been deleted on the edit screen.
    if (!widget.goals.goals.contains(widget.goal)) {
      Navigator.pop(context);
      return;
    }
    refresh();
  }

  
  List<Task> sortedTasks() {
    final list = [...widget.goal.tasks];
    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final dateA = a.deadline ?? DateTime(9999);
      final dateB = b.deadline ?? DateTime(9999);
      return dateA.compareTo(dateB);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFFAD1457),
        title: Text(goal.title),
        actions: [
          TextButton(onPressed: editGoal, child: const Text('Edit')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(label: Text(goal.category.name.toUpperCase())),
            ),
            if (goal.note.isNotEmpty) Text(goal.note),
            const SizedBox(height: 12),
            Text('${goal.doneTasks} / ${goal.totalTasks} done (${goal.percent}%)'),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: goal.percent / 100,
              minHeight: 8,
              color: const Color(0xFFF48FB1),
              backgroundColor: const Color(0xFFFCE4EC),
            ),
            const SizedBox(height: 16),
            if (goal.tasks.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No tasks yet',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('Break this goal into small steps.'),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: openTaskForm, child: const Text('Add Task')),
                    ],
                  ),
                ),
              )
            else ...[
              Text(widget.goals.suggestion(goal.id)),
              const SizedBox(height: 12),
              const Text('Tasks', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 8),
              Expanded(
                child: TaskGrid(
                  tasks: sortedTasks(),
                  now: DateTime.now(),
                  getGoalName: (_) => goal.title,
                  onToggleDone: (task) =>
                      toggleTaskWithUndo(context, widget.tasks, task, refresh),
                  onTapTask: openTaskForm,
                ),
              ),
            ],
          ],
        ),
      ),
      
      floatingActionButton: goal.tasks.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: const Color(0xFFF48FB1),
              foregroundColor: Colors.white,
              onPressed: openTaskForm,
              child: const Icon(Icons.add),
            ),
    );
  }
}