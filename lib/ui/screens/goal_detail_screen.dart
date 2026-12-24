// import 'package:flutter/material.dart';
// import '../../model/goal.dart';
// import '../../service/goal_service.dart';
// import '../../service/task_service.dart';
// import '../widgets/task_grid.dart';
// import 'task_form_screen.dart';

// class GoalDetailScreen extends StatefulWidget {
//   final Goal goal;
//   final GoalService goals;
//   final TaskService tasks;
//   const GoalDetailScreen({super.key, required this.goal, required this.goals, required this.tasks});
//   @override
//   State<GoalDetailScreen> createState() => _GoalDetailScreenState();
// }

// class _GoalDetailScreenState extends State<GoalDetailScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final goal = widget.goal;
//     return Scaffold(
//       appBar: AppBar(title: Text(goal.title)),
//       body: Column(children: [
//         Text(widget.goals.progressText(goal.id)),
//         LinearProgressIndicator(value: goal.percent / 100),
//         Card(child: ListTile(
//           leading: const Icon(Icons.lightbulb_outline),
//           title: Text(widget.goals.suggestion(goal.id)),
//         )),
//         Expanded(child: TaskGrid(list: goal.tasks, goals: widget.goals,
//             tasks: widget.tasks, onChanged: () => setState(() {}))),
//       ]),
//       floatingActionButton: FloatingActionButton(
//         child: const Icon(Icons.add),
//         onPressed: () async {
//           await Navigator.push(context, MaterialPageRoute(builder: (_) =>
//               TaskFormScreen(goals: widget.goals, tasks: widget.tasks, goalId: goal.id)));
//           setState(() {});
//         },
//       ),
//     );
//   }
// }
