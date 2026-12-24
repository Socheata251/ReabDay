enum Priority { high, medium, low }

enum Repeat { none, daily, weekly }

class Task {
  final String id;
  final String goalId;
  String title;
  DateTime? deadline;
  Priority priority;
  Repeat repeat;
  bool isDone;
  String? reminderId;

  Task({
    required this.id,
    required this.goalId,
    required this.title,
    this.deadline,
    this.priority = Priority.low,
    this.repeat = Repeat.none,
    this.isDone = false,
    this.reminderId,
  });

  bool get hasDeadline => deadline != null;

  void toggleDone() {
    isDone = !isDone;
  }

  bool isLate([DateTime? now]) {
    if (isDone || deadline == null) return false;
    final current = now ?? DateTime.now();
    return deadline!.isBefore(current);
  }
  String timeLeft (DateTime now) {
    if (isDone) {
      return 'Done';

    }
    if (deadline == null) {
      return "No deadline";
    }

    if (isLate(now)) {
      return 'late';
    }
    int days = deadline!.difference(now).inDays;
    int hours = deadline!.difference(now).inHours - (days * 24);

    if (days > 0) {
      return '$days days $hours hours left';
    }

    return '$hours hours left';
  }
}
