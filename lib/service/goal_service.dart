import '../model/goal.dart';
import '../model/task.dart';
import 'reminder_service.dart';

class GoalService {
  final List<Goal> _goals = [];
  int _nextId = 1;
  final DateTime Function() _now;

  final ReminderService? reminderService;

  GoalService({DateTime Function()? clock, this.reminderService}) : _now = clock ?? DateTime.now;

  List<Goal> get goals => List.unmodifiable(_goals);

  // null means all categories
  List<Goal> goalsByCategory(Category? category) {
    if (category == null) return goals;
    return goals.where((g) => g.category == category).toList();
  }

  Goal updateGoal(
    String goalId, {
    String? title,
    String? note,
    Category? category,
    DateTime? deadline,
    bool clearDeadline = false,
  }) {
    final goal = getGoal(goalId);
    if (title != null) {
      if (title.trim().isEmpty) {
        throw ArgumentError('Goal title cannot be empty');
      }
      goal.title = title.trim();
    }
    if (note != null)
     goal.note = note;
    if (category != null) 
    goal.category = category;
    if (clearDeadline) {
      goal.deadline = null;
      reminderService?.deleteReminderByTaskId(goal.id);
    } else if (deadline != null) {
      goal.deadline = deadline;
      reminderService?.scheduleFor(goal.id, deadline);
    }
    return goal;
  }

  Goal createGoal({
    required String title,
    String note = '',
    Category category = Category.study,
    DateTime? deadline,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Goal title cannot be empty');
    }
    final goal = Goal(
      id: 'g${_nextId++}',
      title: title.trim(),
      note: note,
      category: category,
      createdAt: _now(),
      deadline: deadline,
    );
    _goals.add(goal);
    if (deadline != null) reminderService?.scheduleFor(goal.id, deadline);
    return goal;
  }

  Goal getGoal(String goalId) {
    return _goals.firstWhere(
      (g) => g.id == goalId,
      orElse: () =>
       throw StateError('Goal not found: $goalId'),
    );
  }

  void deleteGoal(String goalId) {
    final goal = getGoal(goalId);
    for (final task in goal.tasks) {
      reminderService?.deleteReminderByTaskId(task.id);
    }
    reminderService?.deleteReminderByTaskId(goal.id);
    goal.tasks.clear();
    _goals.remove(goal);
  }

  Task? nextTask(String goalId) {
    Task? next;
    for (final task in getGoal(goalId).tasks) {
      if (task.isDone) continue;
      if (next == null || _isMoreUrgent(task, next)) {
        next = task;
      }
    }
    return next;
  }

  bool _isMoreUrgent(Task a, Task b) {
    //without deadline go last
    final dateA = a.deadline ?? DateTime(9999);
    final dateB = b.deadline ?? DateTime(9999);
    if (dateA != dateB) return dateA.isBefore(dateB);
    return a.priority.index < b.priority.index; 
  }

  //  based on tasks left and time left.
  String suggestion(String goalId) {
    final goal = getGoal(goalId);
    if (goal.totalTasks == 0) return 'Add small tasks to start this goal.';
    final next = nextTask(goalId);
    if (next == null) return 'All tasks are done. Well done!';
    final left = goal.totalTasks - goal.doneTasks;
    final start = 'Start with "${next.title}".';
    if (goal.deadline == null) return '$start Set a goal deadline to get a daily plan.';
    final minutes = goal.deadline!.difference(_now()).inMinutes;
    if (minutes <= 0) return 'Goal is late, $left left. $start';
    final days = (minutes / (24 * 60)).ceil(); // round up
    final perDay = (left / days).ceil();
    return '$left left, $days day(s): do $perDay per day. $start';
  }

  String progressText(String goalId) {
    final goal = getGoal(goalId);
    return '${goal.doneTasks} / ${goal.totalTasks} (${goal.percent}%)';
  }
}