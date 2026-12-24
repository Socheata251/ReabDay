import '../model/task.dart';
import 'goal_service.dart';
import 'reminder_service.dart';

class TaskService {
  final GoalService goalService;
  final ReminderService? reminderService;
  int nextId = 1;

  TaskService(this.goalService, [this.reminderService]);

  List<Task> get tasks {

    final List<Task> all = [];

    for (final goal in goalService.goals) {
      for (final task in goal.tasks) {
        all.add(task);
      }
    }

    return all;
  }

 List <Task> getUrgentTasks(){
  List <Task> urgent = [];
  for (var task in tasks) {
    if (task.isDone == false && task.deadline !=null) {
      urgent.add(task);
    }
  }

  for (int i = 0; i < urgent.length; i++) {
    for (int j = i; j < urgent.length; j++) {
      if (urgent[j].deadline!.isBefore(urgent[i].deadline!)) {
        var tmp = urgent[i];
        urgent[i] =urgent[j];
        urgent [j] = tmp;
      }
    }
  }
  return urgent;
 }

  Task createTask({
    required String goalId,
    required String title,
    DateTime? deadline,
    Priority priority = Priority.low,
    Repeat repeat = Repeat.none,
  }) {
    if (title.trim().isEmpty) {
      throw Exception('Task title cannot be empty');
    }

    final goal = goalService.getGoal(goalId);

    final task = Task(
      id: 't${nextId++}',
      goalId: goalId,
      title: title.trim(),
      deadline: deadline,
      priority: priority,
      repeat: repeat,
    );
    if (deadline != null && reminderService != null) {
      final reminder = reminderService!.createReminder(
        taskId: task.id,
        time: deadline,
      );
      task.reminderId = reminder.id;
    }

    goal.tasks.add(task);
    return task;
  }

  Task getTask(String taskId) {
    for (final goal in goalService.goals) {
      
      for (final task in goal.tasks) {
       
        if (task.id == taskId) {
          
          return task;
        }
      }
    }
    throw Exception('Task not found: $taskId');
  }

  List<Task> getTasksByGoal (String goalId) {

    final goal = goalService.getGoal(goalId);


    return goal.tasks;
  }

  Task updateTask({
    required String taskId,
    String? title,
    DateTime? deadline,
    Priority? priority,
    Repeat? repeat,
    bool clearDeadline = false,
  }) {
    final task = getTask(taskId);
    if (title != null) {
      if (title.trim().isEmpty) {
        throw Exception('Task title cannot be empty');
      }
      task.title = title.trim();
    }
    if (priority != null) {
      task.priority = priority;
    }
    if (repeat != null) {
      task.repeat = repeat;
    }
    if (clearDeadline) {
      task.deadline = null;
      if (reminderService != null) {
        reminderService!.deleteReminderByTaskId(task.id);
        task.reminderId = null;
      }
    } else if (deadline != null) {
      task.deadline = deadline;
      if (reminderService != null && !task.isDone) {
        reminderService!.deleteReminderByTaskId(task.id);
        final reminder = reminderService!.createReminder(
          taskId: task.id,
          time: deadline,
        );
        task.reminderId = reminder.id;
      }
    }
    return task;
  }

  Task toggleTaskDone(String taskId) {
    final task = getTask(taskId);
    task.toggleDone();

    if (reminderService != null) {
      if (task.isDone) {
        reminderService!.deleteReminderByTaskId(task.id);
        task.reminderId = null;
      } else if (task.deadline != null) {
        final reminder = reminderService!.createReminder(
          taskId: task.id,
          time: task.deadline!,
        );
        task.reminderId = reminder.id;
      }
    }

    if (task.isDone && task.repeat != Repeat.none && task.deadline != null) {
      DateTime nextDeadline;
      if (task.repeat == Repeat.daily) {
        nextDeadline = task.deadline!.add(Duration(days: 1));
      } else {
        nextDeadline = task.deadline!.add(Duration(days: 7));
      }
      createTask(
        goalId: task.goalId,
        title: task.title,
        deadline: nextDeadline,
        priority: task.priority,
        repeat: task.repeat,
      );
    }

    return task;
  }

  void deleteTask(String taskId) {
    final task = getTask(taskId);
    final goal = goalService.getGoal(task.goalId);

    if (reminderService != null) {
      reminderService!.deleteReminderByTaskId(task.id);
      task.reminderId = null;
    }
    goal.tasks.remove(task);
  }
}
