import '../model/goal.dart';

class GoalService {
  final List<Goal> _goals = [];
  int _nextId = 1;
  final DateTime Function() _now;

  GoalService({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  List<Goal> get goals => List.unmodifiable(_goals);

  Goal updateGoal(
    String goalId, {
    String? title,
    String? note,
    Category? category,
  }){
    final goal = getGoal(goalId);
    if (title != null) {
      if (title.trim().isEmpty) {
        throw ArgumentError('Goal title cannot be empty');
      }
      goal.title = title.trim();
    }
    if (note != null) goal.note = note;
    if (category != null) goal.category = category;
    return goal;
  }


  Goal createGoal({
    required String title,
    String note = '',
    Category category = Category.study,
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
    );
    _goals.add(goal);
    return goal;
  }

  Goal getGoal(String goalId) {
    return _goals.firstWhere(
      (g) => g.id == goalId,
      orElse: () => throw StateError('Goal not found: $goalId'),
    );
  }


  void deleteGoal(String goalId) {
    final goal = getGoal(goalId);
    goal.tasks.clear();
    _goals.remove(goal);
  }

  String progressText(String goalId) {
    final goal = getGoal(goalId);
    return '${goal.doneTasks} / ${goal.totalTasks} (${goal.percent}%)';
  }
}