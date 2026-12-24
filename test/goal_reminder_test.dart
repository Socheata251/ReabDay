import 'package:test/test.dart';
import '../lib/service/goal_service.dart';
import '../lib/service/reminder_service.dart';
import '../lib/service/task_service.dart';

void main() {
  final now = DateTime(2026, 12, 1, 8);
  late ReminderService reminders;
  late GoalService goals;
  late TaskService tasks;

  setUp(() {
    reminders = ReminderService(clock: () => now);
    goals = GoalService(clock: () => now, reminderService: reminders);
    tasks = TaskService(goals, reminders);
  });

  test('suggests tasks per day and which to start', () {
    final g = goals.createGoal(title: 'Exam', deadline: DateTime(2026, 12, 3, 8));
    for (final title in ['A', 'B', 'C', 'D']) {
      tasks.createTask(goalId: g.id, title: title);
    }
    expect(goals.suggestion(g.id), '4 left, 2 day(s): do 2 per day. Start with "A".');
  });

  test('warns when the goal is late', () {
    final g = goals.createGoal(title: 'Exam', deadline: DateTime(2026, 11, 30));
    tasks.createTask(goalId: g.id, title: 'A');
    expect(goals.suggestion(g.id), startsWith('Goal is late'));
  });

  test('reminds 1 day and 1 hour before', () {
    expect(reminders.scheduleFor('x', DateTime(2026, 12, 5)).length, 2);
  });

  test('no reminder for a past deadline', () {
    expect(reminders.scheduleFor('x', DateTime(2026, 11, 1)), isEmpty);
  });

  test('deleting a goal removes its reminders', () {
    final g = goals.createGoal(title: 'Exam', deadline: DateTime(2026, 12, 5));
    tasks.createTask(goalId: g.id, title: 'A', deadline: DateTime(2026, 12, 4));
    goals.deleteGoal(g.id);
    expect(reminders.reminders, isEmpty);
  });
}