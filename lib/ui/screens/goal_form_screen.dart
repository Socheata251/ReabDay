import 'package:flutter/material.dart';
import '../../model/goal.dart';
import '../../service/goal_service.dart';

class GoalFormScreen extends StatefulWidget {
  final GoalService goals;
  final Goal? goal;
  const GoalFormScreen({super.key, required this.goals, this.goal});

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  late final title = TextEditingController(text: widget.goal?.title);
  late final note = TextEditingController(text: widget.goal?.note);
  late Category category = widget.goal?.category ?? Category.study;
  late DateTime? deadline = widget.goal?.deadline;
  String? error;

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
    DateTime startDate = deadline ?? now.add(const Duration(days: 1));
    if (startDate.isBefore(today)) startDate = today;

    final date = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: today,
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: deadline != null
          ? TimeOfDay.fromDateTime(deadline!)
          : const TimeOfDay(hour: 23, minute: 59),
    );
    if (time == null || !mounted) return;

    final picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (picked.isBefore(DateTime.now())) {
      showMessage('Goal deadline cannot be before now');
      return;
    }
    setState(() => deadline = picked);
  }

  @override
  void dispose() {
    title.dispose();
    note.dispose();
    super.dispose();
  }

  void save() {
    if (title.text.trim().isEmpty) {
      setState(() => error = 'Title cannot be empty');
      return;
    }

    
    final newDeadline = deadline;
    if (newDeadline != null && newDeadline != widget.goal?.deadline) {
      if (newDeadline.isBefore(DateTime.now())) {
        showMessage('Goal deadline cannot be before now');
        return;
      }
      final conflict = widget.goal?.tasks.any((t) =>
              !t.isDone &&
              t.deadline != null &&
              t.deadline!.isAfter(newDeadline)) ??
          false;
      if (conflict) {
        showMessage('Some tasks end after this date. Change them first.');
        return;
      }
    }

    if (widget.goal == null) {
      widget.goals.createGoal(
          title: title.text,
          note: note.text,
          category: category,
          deadline: deadline);
    } else {
      widget.goals.updateGoal(widget.goal!.id,
          title: title.text,
          note: note.text,
          category: category,
          deadline: deadline,
          clearDeadline: deadline == null);
    }
    Navigator.pop(context);
  }

  Future<void> delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this goal?'),
        content: const Text(
            'The goal and all its tasks and reminders will be deleted. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    widget.goals.deleteGoal(widget.goal!.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.goal == null ? 'Add Goal' : 'Edit Goal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
              controller: title,
              decoration:
                  InputDecoration(labelText: 'Title', errorText: error)),
          TextField(
              controller: note,
              decoration:
                  const InputDecoration(labelText: 'Note (optional)')),
          ListTile(
            title: Text(deadline == null
                ? 'Goal deadline (optional)'
                : formatDeadline(deadline!)),
            onTap: pickDeadline,
            trailing: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => deadline = null)),
          ),
          SegmentedButton<Category>(
            segments: [
              for (final c in Category.values)
                ButtonSegment(value: c, label: Text(c.name))
            ],
            selected: {category},
            onSelectionChanged: (s) => setState(() => category = s.first),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: save, child: const Text('Save Goal')),
          if (widget.goal != null)
            TextButton(onPressed: delete, child: const Text('Delete Goal')),
        ],
      ),
    );
  }
}