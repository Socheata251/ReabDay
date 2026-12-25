import 'package:flutter/material.dart';
import '../../model/task.dart';

class TaskGrid extends StatelessWidget {
  final List<Task> tasks;
  final DateTime now;
  final String Function(String goalId) getGoalName;
  final void Function(Task task) onToggleDone;
  final void Function(Task task)? onTapTask;

  const TaskGrid({
    super.key,
    required this.tasks,
    required this.now,
    required this.getGoalName,
    required this.onToggleDone,
    this.onTapTask,
  });

  String formatDeadline(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    int hour = date.hour % 12;
    if (hour == 0) {
      hour = 12;
    }
    String minute = date.minute.toString().padLeft(2, '0');
    String period = 'AM';
    if (date.hour >= 12) {
      period = 'PM';
    }
    return '${months[date.month - 1]} ${date.day}, $hour:$minute $period';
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
    return '';
  }

  String getStatusLabel(Task task) {
    if (task.isDone) {
      return 'DONE';
    }
    if (task.deadline == null) {
      return 'NO DATE';
    }
    if (task.isLate(now)) {
      return 'LATE';
    }
    int hoursLeft = task.deadline!.difference(now).inHours;
    if (hoursLeft < 24) {
      return 'TODAY';
    }
    return 'LATER';
  }

  Color getBadgeBgColor(String status) {
    if (status == 'LATE') {
      return const Color(0xFFFFE4E6);
    }
    if (status == 'TODAY') {
      return const Color(0xFFFFF0DB);
    }
    if (status == 'LATER') {
      return const Color(0xFFE8F5E9);
    }
    return const Color(0xFFFCE4EC);
  }

  Color getBadgeTextColor(String status) {
    if (status == 'LATE') {
      return const Color(0xFFD32F2F);
    }
    if (status == 'TODAY') {
      return const Color(0xFFE65100);
    }
    if (status == 'LATER') {
      return const Color(0xFF2E7D32);
    }
    return const Color(0xFFAD1457);
  }

  String buildSubtitle(Task task) {
    if (task.isDone) {
      return 'Done';
    }
    String text;
    if (task.deadline == null) {
      text = 'No deadline | ${formatPriority(task.priority)}';
    } else {
      text = '${formatDeadline(task.deadline!)} | ${formatPriority(task.priority)}';
    }
    if (task.repeat != Repeat.none) {
      text = '$text | ${formatRepeat(task.repeat)}';
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          'No tasks yet.\nTap + to add one!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.pink.shade300),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final status = getStatusLabel(task);
        String countdown;
        if (task.deadline == null && !task.isDone) {
          countdown = 'No countdown';
        } else {
          countdown = task.timeLeft(now);
        }

        Color cardColor = Colors.white;
        if (task.isDone) {
          cardColor = const Color(0xFFFCE4EC);
        }

        return GestureDetector(
          onTap: () {
            if (onTapTask != null) {
              onTapTask!(task);
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF8D0DC)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: task.isDone,
                  activeColor: const Color(0xFFF48FB1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  side: const BorderSide(color: Color(0xFFF48FB1), width: 1.5),
                  onChanged: (value) {
                    onToggleDone(task);
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF48FB1),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              getGoalName(task.goalId),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.pink.shade400,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: task.isDone
                              ? Colors.grey
                              : const Color(0xFF3A2029),
                          decoration:
                              task.isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        buildSubtitle(task),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getBadgeBgColor(status),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: getBadgeTextColor(status),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      countdown,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: getBadgeTextColor(status),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
