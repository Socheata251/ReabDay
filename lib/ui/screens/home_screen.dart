import 'package:flutter/material.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../theme/app_theme.dart';
import '../widgets/task_grid.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;

  const HomeScreen({
    super.key,
    required this.goals,
    required this.tasks,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedFilter = 'All';

  List<Task> getFilteredTasks(DateTime now) {
    List<Task> result = [];

    for (final task in widget.tasks.tasks) {
      if (selectedFilter == 'All') {
        result.add(task);
      } else if (selectedFilter == 'Late') {
        if (task.isLate(now)) {
          result.add(task);
        }
      } else if (selectedFilter == 'Today') {
        if (!task.isDone && task.deadline != null && !task.isLate(now)) {
          int hoursLeft = task.deadline!.difference(now).inHours;
          if (hoursLeft < 24) {
            result.add(task);
          }
        }
      } else if (selectedFilter == 'Later') {
        if (!task.isDone && task.deadline != null && !task.isLate(now)) {
          int hoursLeft = task.deadline!.difference(now).inHours;
          if (hoursLeft >= 24) {
            result.add(task);
          }
        }
      }
    }

    return result;
  }

  String getGoalName(String goalId) {
    for (final goal in widget.goals.goals) {
      if (goal.id == goalId) {
        return goal.title;
      }
    }
    return 'Goal';
  }

  void openAddTask() {
    if (widget.goals.goals.isEmpty) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(
          goals: widget.goals,
          tasks: widget.tasks,
        ),
      ),
    ).then((value) {
      setState(() {});
    });
  }

  void openEditTask(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskFormScreen(
          goals: widget.goals,
          tasks: widget.tasks,
          existingTask: task,
        ),
      ),
    ).then((value) {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final filteredTasks = getFilteredTasks(now);
    final filterNames = ['All', 'Late', 'Today', 'Later'];

    return Scaffold(
      backgroundColor: AppColors.bgPink,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.softPink,
        foregroundColor: Colors.white,
        onPressed: openAddTask,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ReabDay',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkPink,
                  ),
                ),
                Text(
                  '${now.day}/${now.month}/${now.year}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.darkPink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final name in filterNames)
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        selectedFilter = name;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: selectedFilter == name
                          ? AppColors.softPink
                          : Colors.white,
                      foregroundColor: selectedFilter == name
                          ? Colors.white
                          : AppColors.darkPink,
                    ),
                    child: Text(name),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TaskGrid(
                tasks: filteredTasks,
                now: now,
                getGoalName: getGoalName,
                onToggleDone: (task) {
                  setState(() {
                    widget.tasks.toggleTaskDone(task.id);
                  });
                },
                onTapTask: openEditTask,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
