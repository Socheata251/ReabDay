import 'package:flutter/material.dart';
import '../../model/task.dart';
import '../../service/task_service.dart';


void toggleTaskWithUndo(
  BuildContext context,
  TaskService tasks,
  Task task,
  VoidCallback refresh,
) {
  final oldIds = tasks.tasks.map((t) => t.id).toSet();
  tasks.toggleTaskDone(task.id);
  
  final newIds = tasks.tasks.map((t) => t.id).where((id) => !oldIds.contains(id)).toList();
  refresh();

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  if (!task.isDone) return;

  messenger.showSnackBar(
    SnackBar(
      content: const Text('Task marked done'),
      persist: false, // close by itself even with an action
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
         
          if (!tasks.tasks.contains(task) || !task.isDone) return;
          for (final id in newIds) {
            if (tasks.tasks.any((t) => t.id == id)) tasks.deleteTask(id);
          }
          tasks.toggleTaskDone(task.id);
          refresh();
        },
      ),
    ),
  );
}