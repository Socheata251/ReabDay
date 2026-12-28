import 'package:test/test.dart';

import '../lib/model/goal.dart';
import '../lib/service/goal_service.dart';

void main() {
  test('filter goals by category', () {
    final goals = GoalService();
    goals.createGoal(title: 'Exam');
    goals.createGoal(title: 'Run', category: Category.health);

    expect(goals.goalsByCategory(null).length, 2);
    expect(goals.goalsByCategory(Category.health).single.title, 'Run');
    expect(goals.goalsByCategory(Category.work), isEmpty);
  });
}