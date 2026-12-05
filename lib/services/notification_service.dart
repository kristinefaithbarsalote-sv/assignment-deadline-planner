import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';
import 'web_notifier.dart';

class _Reminder {
  final int slot;
  final DateTime time;
  final String message;

  const _Reminder(
    this.slot,
    this.time,
    this.message,
  );
}


class NotificationService {
  NotificationService._();

  static const int _slots = 3;

  // ---------------------------------------------------------------
  // Phone (Android)
  // ---------------------------------------------------------------
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _ready = false;

  static const String _channelId = 'deadline_reminders';
  static const String _channelName = 'Deadline reminders';
  static const String _channelDescription =
      'Reminders before assignment deadlines';

  // ---------------------------------------------------------------
  // Chrome (web)
  // ---------------------------------------------------------------
  static final Map<String, Timer> _webTimers = {};

  static bool _webReady = false;
  static bool _askedWebPermission = false;

  /// Call once from main(), before runApp().
  static Future<void> initialize() async {
    if (kIsWeb) {
      _webReady = true;
      return;
    }

    try {
      tz_data.initializeTimeZones();

      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        ),
      );

      await _plugin.initialize(
        settings: settings,
      );

      final AndroidFlutterLocalNotificationsPlugin? android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      unawaited(
        android?.requestNotificationsPermission(),
      );

      _ready = true;
    } catch (error) {
      debugPrint('Notification setup failed: $error');
    }
  }


  static int _notificationId(String taskId, int slot) {
    final int value = int.tryParse(taskId) ?? taskId.hashCode;

    return (value.abs() % 700000000) * _slots + slot;
  }

  /// Lists the reminders of an assignment that are still in the future.
  /// Finished assignments get none.
  static List<_Reminder> _upcomingReminders(Task task) {
    if (task.isCompleted) {
      return [];
    }

    final DateTime now = DateTime.now();

    final List<_Reminder> all = [
      _Reminder(
        0,
        task.dueDate.subtract(const Duration(days: 1)),
        'Due in 1 day',
      ),
      _Reminder(
        1,
        task.dueDate.subtract(const Duration(hours: 1)),
        'Due in 1 hour',
      ),
      _Reminder(
        2,
        task.dueDate,
        'Due now',
      ),
    ];

    return all.where((reminder) {
      return reminder.time.isAfter(now);
    }).toList();
  }

  /// Schedules the reminders of an assignment.
  ///
  /// [askPermission] is false when reminders are restored at app start,
  /// because the browser only allows the permission question right
  /// after a tap or click.
  static Future<void> scheduleTaskReminder(
    Task task, {
    bool askPermission = true,
  }) async {
    // Remove old reminders first, so nothing is duplicated.
    await cancelTaskReminder(task.id);

    final List<_Reminder> reminders = _upcomingReminders(task);

    if (reminders.isEmpty) {
      return;
    }

    if (kIsWeb) {
      await _scheduleOnWeb(task, reminders, askPermission);
      return;
    }

    if (!_ready) {
      return;
    }

    for (final _Reminder reminder in reminders) {
      try {
        await _plugin.zonedSchedule(
          id: _notificationId(task.id, reminder.slot),
          title: task.title,
          body: '${task.subject}: ${reminder.message}',
          scheduledDate: tz.TZDateTime.from(
            reminder.time,
            tz.local,
          ),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDescription,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          // Inexact mode needs no special exact-alarm permission.
          // The reminder may arrive a few minutes late.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (error) {
        debugPrint('Could not schedule reminder: $error');
      }
    }
  }

  static Future<void> _scheduleOnWeb(
    Task task,
    List<_Reminder> reminders,
    bool askPermission,
  ) async {
    if (!_webReady) {
      return;
    }

    try {
      if (WebNotifier.permission != 'granted' &&
          askPermission &&
          !_askedWebPermission) {
        _askedWebPermission = true;

        await WebNotifier.requestPermission();
      }

      if (WebNotifier.permission != 'granted') {
        return;
      }

      for (final _Reminder reminder in reminders) {
        final String key = '${task.id}_${reminder.slot}';

        _webTimers[key]?.cancel();

        _webTimers[key] = Timer(
          reminder.time.difference(DateTime.now()),
          () {
            _webTimers.remove(key);

            WebNotifier.show(
              task.title,
              '${task.subject}: ${reminder.message}',
            );
          },
        );
      }
    } catch (error) {
      debugPrint('Could not schedule web reminder: $error');
    }
  }

  /// Chrome forgets its timers when the page is reloaded, so call this
  /// at app start to set them again. The phone keeps its schedule by
  /// itself, so this does nothing there.
  static Future<void> restoreReminders(List<Task> tasks) async {
    if (!kIsWeb) {
      return;
    }

    for (final Task task in tasks) {
      await scheduleTaskReminder(
        task,
        askPermission: false,
      );
    }
  }

  /// Removes all reminders of an assignment that was deleted
  /// or marked as completed.
  static Future<void> cancelTaskReminder(String taskId) async {
    if (kIsWeb) {
      for (int slot = 0; slot < _slots; slot++) {
        _webTimers.remove('${taskId}_$slot')?.cancel();
      }

      return;
    }

    if (!_ready) {
      return;
    }

    for (int slot = 0; slot < _slots; slot++) {
      try {
        await _plugin.cancel(
          id: _notificationId(taskId, slot),
        );
      } catch (error) {
        debugPrint('Could not cancel reminder: $error');
      }
    }
  }
}