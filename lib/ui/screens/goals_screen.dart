import 'package:flutter/material.dart';
import '../../model/goal.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';

class GoalsScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;
  const GoalsScreen({super.key, required this.goals, required this.tasks});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  Category? selectedCategory; // null = All

  Future<void> openForm() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => GoalFormScreen(goals: widget.goals)));
    setState(() {});
  }

  Future<void> openDetail(Goal goal) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) =>
        GoalDetailScreen(goal: goal, goals: widget.goals, tasks: widget.tasks)));
    setState(() {});
  }

  Widget goalCard(Goal goal) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF8D0DC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => openDetail(goal),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      goal.category.name.toUpperCase(),
                      style: const TextStyle(fontSize: 11, color: Color(0xFFAD1457)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text('${goal.doneTasks} / ${goal.totalTasks} tasks done'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: goal.percent / 100,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFFF48FB1),
                      backgroundColor: const Color(0xFFFCE4EC),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('${goal.percent}%'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget filterButton(String label, Category? category) {
    final selected = selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
        onPressed: () => setState(() => selectedCategory = category),
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? const Color(0xFFF48FB1) : Colors.white,
          foregroundColor: selected ? Colors.white : const Color(0xFFAD1457),
        ),
        child: Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shownGoals = widget.goals.goalsByCategory(selectedCategory);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFFAD1457),
        title: const Text('My Goals', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: openForm, icon: const Icon(Icons.add)),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                filterButton('All', null),
                for (final c in Category.values)
                  filterButton(c.name[0].toUpperCase() + c.name.substring(1), c),
              ],
            ),
          ),
          Expanded(
            child: shownGoals.isEmpty
                ? const Center(child: Text('No goals yet. Tap + to add one.'))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final goal in shownGoals) goalCard(goal),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}