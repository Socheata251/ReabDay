import 'package:flutter/material.dart';

import '../../model/goal.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../widgets/task_grid.dart';
import 'goal_form_screen.dart';
import 'task_form_screen.dart';

class GoalDetailScreen extends StatefulWidget {
  final Goal goal;
  final GoalService goals;
  final TaskService tasks;
  const GoalDetailScreen({
    super.key,
    required this.goal,
    required this.goals,
    required this.tasks,
  });
  @override
  State<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends State<GoalDetailScreen> {
  Future<void> editGoal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalFormScreen(goals: widget.goals, goal: widget.goal),
      ),
    );
    if (!mounted) return;

    // the goal may have been deleted on the edit screen
    if (!widget.goals.goals.contains(widget.goal)) {
      Navigator.pop(context);
      return;
    }
    setState(() {});
  }

  // open the task form: no task means add, a task means edit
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
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: editGoal),
        ],
      ),
      body: Column(
        children: [
          Text(widget.goals.progressText(goal.id)),
          LinearProgressIndicator(value: goal.percent / 100),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(widget.goals.suggestion(goal.id)),
            ),
          ),
          Expanded(
            child: TaskGrid(
              tasks: goal.tasks,
              now: DateTime.now(),
              getGoalName: (_) => goal.title,
              onToggleDone: (task) {
                setState(() => widget.tasks.toggleTaskDone(task.id));
              },
              onTapTask: openTaskForm,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openTaskForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}