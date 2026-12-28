import 'category.dart';
import 'task.dart';

export 'category.dart';

class Goal {
  final String id;
  String title;
  String note;
  Category category;
  final DateTime createdAt;
  DateTime? deadline;
  final List<Task> tasks = [];

  Goal({
    required this.id,
    required this.title,
    this.note = '',
    this.category = Category.study,
    required this.createdAt,
    this.deadline,
  });

  int get totalTasks => tasks.length;

  int get doneTasks {
    int count = 0;
    for (final task in tasks) {
      if (task.isDone) {
        count++;
      }
    }
    return count;
  }

  int get percent {
    if (totalTasks == 0) {
      return 0;
    }
    return ((doneTasks / totalTasks) * 100).round();
  }
}