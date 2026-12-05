import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import 'notification_service.dart';

class TaskStorage {
  static const String boxName = 'tasks';

  static Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  static Box get box => Hive.box(boxName);

  static List<Task> getTasks() {
    final List<Task> tasks = box.values.map<Task>((value) {
      final map = Map<dynamic, dynamic>.from(value as Map);

      return Task.fromMap(map);
    }).toList();

    tasks.sort(
      (a, b) => a.dueDate.compareTo(b.dueDate),
    );

    return tasks;
  }

  static Future<void> addTask(Task task) async {
    await box.put(
      task.id,
      task.toMap(),
    );

    await NotificationService.scheduleTaskReminder(task);
  }

  static Future<void> updateTask(Task task) async {
    await box.put(
      task.id,
      task.toMap(),
    );
  }

  static Future<void> deleteTask(String id) async {
    await box.delete(id);

    await NotificationService.cancelTaskReminder(id);
  }

  static Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;

    await updateTask(task);

    if (task.isCompleted) {
      await NotificationService.cancelTaskReminder(task.id);
    } else {
      await NotificationService.scheduleTaskReminder(task);
    }
  }
}