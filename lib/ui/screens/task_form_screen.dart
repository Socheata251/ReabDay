import 'package:flutter/material.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';
import '../theme/app_theme.dart';

class TaskFormScreen extends StatefulWidget {
  final GoalService goals;
  final TaskService tasks;
  final Task? existingTask;
  
  final String? goalId;

  const TaskFormScreen({
    super.key,
    required this.goals,
    required this.tasks,
    this.existingTask,
    this.goalId,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final titleController = TextEditingController();
  late String selectedGoalId;

  Priority selectedPriority = Priority.low;
  Repeat selectedRepeat = Repeat.none;
  DateTime? selectedDeadline;

  @override
  void initState() {
    super.initState();

    if (widget.existingTask != null) {

      titleController.text = widget.existingTask!.title;
      selectedGoalId = widget.existingTask!.goalId;
      selectedPriority = widget.existingTask!.priority;
      selectedRepeat = widget.existingTask!.repeat;
      selectedDeadline = widget.existingTask!.deadline;
      
    } else {
            selectedGoalId = widget.goalId ?? widget.goals.goals.first.id;
    }
  }

  String formatPriority(Priority priority) {
    if (priority == Priority.high) {
      return 'High';
    }
    if (priority == Priority.medium) {
      return 'Medium';
    }
    return 'Low';
  }

  String formatRepeat(Repeat repeat) {
    if (repeat == Repeat.daily) {
      return 'Every day';
    }
    if (repeat == Repeat.weekly) {
      return 'Every week';
    }
    return 'No repeat';
  }

  Future<void> pickDeadline() async {
    DateTime startDate = DateTime.now().add(const Duration(days: 1));
    if (selectedDeadline != null) {
      startDate = selectedDeadline!;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        selectedDeadline = DateTime(
          picked.year,
          picked.month,
          picked.day,
          23,
          59,
        );
      });
    }
  }

  void saveTask() {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task title cannot be empty')),
      );
      return;
    }

    if (widget.existingTask == null) {
      widget.tasks.createTask(
        goalId: selectedGoalId,
        title: titleController.text,
        deadline: selectedDeadline,
        priority: selectedPriority,
        repeat: selectedRepeat,
      );
    } else {
      widget.tasks.updateTask(
        taskId: widget.existingTask!.id,
        title: titleController.text,
        deadline: selectedDeadline,
        priority: selectedPriority,
        repeat: selectedRepeat,
        clearDeadline: selectedDeadline == null,
      );
    }
    Navigator.pop(context, true);
  }

  void deleteTask() {
    widget.tasks.deleteTask(widget.existingTask!.id);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingTask != null;

    List<DropdownMenuItem<String>> goalItems = [];
    for (final goal in widget.goals.goals) {
      goalItems.add(
        DropdownMenuItem(
          value: goal.id,
          child: Text(goal.title),
        ),
      );
    }

    List<DropdownMenuItem<Priority>> priorityItems = [];
    for (final p in Priority.values) {
      priorityItems.add(
        DropdownMenuItem(
          value: p,
          child: Text(formatPriority(p)),
        ),
      );
    }

    List<DropdownMenuItem<Repeat>> repeatItems = [];
    for (final r in Repeat.values) {
      repeatItems.add(
        DropdownMenuItem(
          value: r,
          child: Text(formatRepeat(r)),
        ),
      );
    }

    String deadlineLabel = 'Pick Deadline (Optional)';
    if (selectedDeadline != null) {
      deadlineLabel =
          '${selectedDeadline!.year}-${selectedDeadline!.month}-${selectedDeadline!.day}';
    }

    return Scaffold(
      backgroundColor: AppColors.bgPink,
      appBar: AppBar(
        backgroundColor: AppColors.bgPink,
        foregroundColor: AppColors.darkPink,
        elevation: 0,
        title: Text(
          isEdit ? 'Edit Task' : 'New Task',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: deleteTask,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Task Title',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedGoalId,
              decoration: InputDecoration(
                labelText: 'Goal',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: goalItems,
              onChanged: isEdit
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          selectedGoalId = value;
                        });
                      }
                    },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Priority>(
              value: selectedPriority,
              decoration: InputDecoration(
                labelText: 'Priority',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: priorityItems,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedPriority = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Repeat>(
              value: selectedRepeat,
              decoration: InputDecoration(
                labelText: 'Repeat',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: repeatItems,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedRepeat = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkPink,
                      side: const BorderSide(color: AppColors.softPink),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: pickDeadline,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(deadlineLabel),
                  ),
                ),
                if (selectedDeadline != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      setState(() {
                        selectedDeadline = null;
                      });
                    },
                  ),
                ],
              ],
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.softPink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: saveTask,
              child: Text(
                isEdit ? 'Save Changes' : 'Add Task',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
