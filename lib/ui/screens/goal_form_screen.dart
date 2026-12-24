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

  Future<void> pickDeadline() async {
    final date = await showDatePicker(context: context,
        initialDate: deadline ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (date == null || !mounted) return;
    setState(() => deadline = DateTime(date.year, date.month, date.day, 23, 59));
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
    if (widget.goal == null) {
      widget.goals.createGoal(title: title.text, note: note.text, category: category, deadline: deadline);
    } else {
      widget.goals.updateGoal(widget.goal!.id, title: title.text, note: note.text,
          category: category, deadline: deadline, clearDeadline: deadline == null);
    }
    Navigator.pop(context);
  }

  Future<void> delete() async {
    final yes = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Delete this goal?'),
      content: const Text('Its tasks will be deleted too.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
      ],
    ));
    if (yes != true || !mounted) return;
    widget.goals.deleteGoal(widget.goal!.id);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.goal == null ? 'Add Goal' : 'Edit Goal')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: title, decoration: InputDecoration(labelText: 'Title', errorText: error)),
        TextField(controller: note, decoration: const InputDecoration(labelText: 'Note (optional)')),
        ListTile(
          title: Text(deadline == null ? 'Goal deadline (optional)' : deadline.toString().substring(0, 10)),
          onTap: pickDeadline,
          trailing: IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => deadline = null)),
        ),
        SegmentedButton<Category>(
          segments: [for (final c in Category.values) ButtonSegment(value: c, label: Text(c.name))],
          selected: {category},
          onSelectionChanged: (s) => setState(() => category = s.first),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: save, child: const Text('Save Goal')),
        if (widget.goal != null) TextButton(onPressed: delete, child: const Text('Delete Goal')),
      ]),
    );
  }
}
