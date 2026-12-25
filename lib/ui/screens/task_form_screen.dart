import 'package:flutter/material.dart';
import '../../model/goal.dart';
import '../../model/task.dart';
import '../../service/goal_service.dart';
import '../../service/task_service.dart';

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
  String? titleError;
  String? deadlineError;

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

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Goal? get selectedGoal {
    for (final goal in widget.goals.goals) {
      if (goal.id == selectedGoalId) {
        return goal;
      }
    }
    return null;
  }

  String formatDeadline(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    int hour = date.hour % 12;
    if (hour == 0) hour = 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${months[date.month - 1]} ${date.day}, ${date.year} • $hour:$minute $period';
  }

  Future<void> pickDeadline() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final goalDeadline = selectedGoal?.deadline;

    if (goalDeadline != null && goalDeadline.isBefore(now)) {
      setState(() {
        deadlineError = 'The selected goal deadline has already passed';
      });
      return;
    }

    final maxDate = goalDeadline != null
        ? DateTime(goalDeadline.year, goalDeadline.month, goalDeadline.day)
        : DateTime(2030);

    DateTime startDate = selectedDeadline ?? now.add(const Duration(days: 1));
    if (startDate.isBefore(today)) {
      startDate = today;
    }
    if (startDate.isAfter(maxDate)) {
      startDate = maxDate;
    }

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: today,
      lastDate: maxDate,
    );
    if (pickedDate == null || !mounted) return;

    final initialTime = selectedDeadline != null
        ? TimeOfDay.fromDateTime(selectedDeadline!)
        : TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      initialEntryMode: TimePickerEntryMode.inputOnly,
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (combined.isBefore(DateTime.now())) {
      setState(() {
        deadlineError = 'Task deadline cannot be before now';
      });
      return;
    }

    if (goalDeadline != null && combined.isAfter(goalDeadline)) {
      setState(() {
        deadlineError =
            'Task deadline cannot be later than goal deadline (${formatDeadline(goalDeadline)})';
      });
      return;
    }

    setState(() {
      selectedDeadline = combined;
      deadlineError = null;
    });
  }

  void saveTask() {
    String? nextTitleError;
    String? nextDeadlineError;

    if (titleController.text.trim().isEmpty) {
      nextTitleError = 'Task title cannot be empty';
    }

    final goalDeadline = selectedGoal?.deadline;
    if (selectedDeadline != null && selectedDeadline!.isBefore(DateTime.now())) {
      nextDeadlineError = 'Task deadline cannot be before now';
    } else if (selectedDeadline != null &&
        goalDeadline != null &&
        selectedDeadline!.isAfter(goalDeadline)) {
      nextDeadlineError =
          'Task deadline cannot be later than goal deadline (${formatDeadline(goalDeadline)})';
    }

    if (nextTitleError != null || nextDeadlineError != null) {
      setState(() {
        titleError = nextTitleError;
        deadlineError = nextDeadlineError;
      });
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

    String deadlineLabel = 'Pick Deadline & Time (Optional)';
    if (selectedDeadline != null) {
      deadlineLabel = formatDeadline(selectedDeadline!);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFFAD1457),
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
              onChanged: (_) {
                if (titleError != null) {
                  setState(() {
                    titleError = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'Task Title',
                errorText: titleError,
                errorStyle: const TextStyle(color: Colors.red),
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
                          deadlineError = null;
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
                      foregroundColor: const Color(0xFFAD1457),
                      side: BorderSide(
                        color: deadlineError != null
                            ? Colors.red
                            : const Color(0xFFF48FB1),
                      ),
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
                        deadlineError = null;
                      });
                    },
                  ),
                ],
              ],
            ),
            if (deadlineError != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  deadlineError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            ],
            if (selectedGoal?.deadline != null) ...[
              const SizedBox(height: 6),
              Text(
                'Goal deadline: ${formatDeadline(selectedGoal!.deadline!)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF48FB1),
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
