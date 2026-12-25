import 'package:flutter/material.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../widgets/grid_card.dart';
import 'goal_form_screen.dart';

class GoalsScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;
  const GoalsScreen({super.key, required this.goals, required this.tasks});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  Future<void> openForm([String? goalId]) async {
    final goal = goalId == null ? null : widget.goals.getGoal(goalId);
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => GoalFormScreen(goals: widget.goals, goal: goal)));
    setState(() {}); // refresh the grid
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          for (final goal in widget.goals.goals)
            GridCard(goal: goal, onTap: () => openForm(goal.id)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}