import 'package:test/test.dart';

import 'package:your_app_name/service/goal_service.dart';
import 'package:your_app_name/service/task_service.dart';

void main() {
  final now = DateTime(2026, 11, 16, 10, 0);
  late GoalService goalService;

  setUp(() {
    goalService = GoalService(clock: () => now);
  });

  test('NORMAL: create a goal with a valid title', () {
    final goal = goalService.createGoal(title: 'Pass Mobile Dev');

    expect(goal.title, 'Pass Mobile Dev');
    expect(goal.createdAt, now);
    expect(goalService.goals.length, 1);
  });

  test('NORMAL: delete goal removes it from the list', () {
    final goal = goalService.createGoal(title: 'Pass Mobile Dev');

    goalService.deleteGoal(goal.id);

    expect(goalService.goals.isEmpty, true);
  });

  test('NORMAL: progress text with one of two tasks done', () {
    final taskService = TaskService(goalService);
    final goal = goalService.createGoal(title: 'Study Flutter');
    final task1 = taskService.createTask(goalId: goal.id, title: 'Task 1');
    taskService.createTask(goalId: goal.id, title: 'Task 2');

    taskService.toggleTaskDone(task1.id);

    expect(goalService.progressText(goal.id), '1 / 2 (50%)');
  });

  test('INVALID: empty title is not saved', () {
    expect(() => goalService.createGoal(title: ' '), throwsException);
    expect(goalService.goals.isEmpty, true);
  });

  test('INVALID: get goal that does not exist', () {
    expect(() => goalService.getGoal('g999'), throwsException);
  });

  test('INVALID: delete goal that does not exist', () {
    expect(() => goalService.deleteGoal('g999'), throwsException);
  });

  test('SPECIAL: goal with no tasks shows 0 / 0 (0%)', () {
    final goal = goalService.createGoal(title: 'Empty');

    expect(goalService.progressText(goal.id), '0 / 0 (0%)');
  });
}