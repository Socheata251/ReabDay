import 'package:flutter/material.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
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
  String? addTaskError;

  List<Task> getFilteredTasks(DateTime now) {
    final urgentTasks = widget.tasks.getUrgentTasks();
    List<Task> result = [];

    if (selectedFilter == 'All') {
      for (final task in urgentTasks) {
        result.add(task);
      }
      for (final task in widget.tasks.tasks) {
        if (!task.isDone && task.deadline == null) {
          result.add(task);
        }
      }
      for (final task in widget.tasks.tasks) {
        if (task.isDone) {
          result.add(task);
        }
      }
      return result;
    }

    for (final task in urgentTasks) {
      if (selectedFilter == 'Late') {
        if (task.isLate(now)) {
          result.add(task);
        }
      } else if (selectedFilter == 'Today') {
        if (!task.isLate(now)) {
          int hoursLeft = task.deadline!.difference(now).inHours;
          if (hoursLeft < 24) {
            result.add(task);
          }
        }
      } else if (selectedFilter == 'Later') {
        if (!task.isLate(now)) {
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
      setState(() {
        addTaskError = 'You need to create a goal first';
      });
      return;
    }
    if (addTaskError != null) {
      setState(() {
        addTaskError = null;
      });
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
    final showNoGoalError = addTaskError != null && widget.goals.goals.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        elevation: 0,
        title: const Text(
          'ReabDay',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFAD1457),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${now.day}/${now.month}/${now.year}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFFAD1457),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            backgroundColor: const Color(0xFFF48FB1),
            foregroundColor: Colors.white,
            onPressed: openAddTask,
            child: const Icon(Icons.add),
          ),
          if (showNoGoalError) ...[
            const SizedBox(height: 6),
            Text(
              addTaskError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                          ? const Color(0xFFF48FB1)
                          : Colors.white,
                      foregroundColor: selectedFilter == name
                          ? Colors.white
                          : const Color(0xFFAD1457),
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
