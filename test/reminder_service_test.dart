import 'package:test/test.dart';

import 'package:reabday/service/reminder_service.dart';

void main() {
  late ReminderService reminderService;
  final time = DateTime(2026, 12, 1, 9, 0);

  setUp(() {
    reminderService = ReminderService();
  });

  test('NORMAL: create reminder with task id and time', () {
    final reminder = reminderService.createReminder(taskId: 't1', time: time);

    expect(reminder.taskId, 't1');
    expect(reminder.time, time);
    expect(reminderService.reminders.length, 1);
  });

  test('NORMAL: get reminder by id', () {
    final reminder = reminderService.createReminder(taskId: 't1', time: time);

    final found = reminderService.getReminder(reminder.id);

    expect(found.id, reminder.id);
  });

  test('NORMAL: get reminder by task id', () {
    reminderService.createReminder(taskId: 't1', time: time);

    final found = reminderService.getReminderByTaskId('t1');

    expect(found, isNotNull);
    expect(found!.taskId, 't1');
  });

  test('NORMAL: update reminder time', () {
    final newTime = DateTime(2026, 12, 2, 10, 0);
    final reminder = reminderService.createReminder(taskId: 't1', time: time);

    final updated = reminderService.updateReminder(reminder.id, newTime);

    expect(updated.time, newTime);
    expect(reminderService.getReminder(reminder.id).time, newTime);
  });

  test('NORMAL: delete reminder by id', () {
    final reminder = reminderService.createReminder(taskId: 't1', time: time);

    reminderService.deleteReminder(reminder.id);

    expect(reminderService.reminders.isEmpty, true);
  });

  test('NORMAL: delete reminder by task id', () {
    reminderService.createReminder(taskId: 't1', time: time);

    reminderService.deleteReminderByTaskId('t1');

    expect(reminderService.reminders.isEmpty, true);
  });

  test('INVALID: get reminder that does not exist', () {
    expect(() => reminderService.getReminder('r999'), throwsException);
  });

  test('INVALID: update reminder that does not exist', () {
    expect(() => reminderService.updateReminder('r999', time), throwsException);
  });

  test('INVALID: delete reminder that does not exist', () {
    expect(() => reminderService.deleteReminder('r999'), throwsException);
  });

  test('SPECIAL: get reminder by task id when there is none', () {
    expect(reminderService.getReminderByTaskId('t1'), isNull);
  });
}