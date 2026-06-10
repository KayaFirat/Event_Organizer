import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../data/models/event_model.dart';

class AlarmService {
  static final AlarmService instance = AlarmService._();
  AlarmService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Already initialised by NotificationService — no extra setup needed
  }

  Future<void> scheduleForEvent(EventModel event) async {
    if (!event.alarmEnabled) return;

    final alarmTime = _resolveAlarmTime(event);
    if (alarmTime == null || alarmTime.isBefore(DateTime.now())) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_channel',
        'Alarms',
        importance: Importance.max,
        priority: Priority.max,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      _idForEvent(event.id!),
      '⏰ ${event.title}',
      _offsetLabel(event.alarmOffset),
      tz.TZDateTime.from(alarmTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelForEvent(String eventId) async {
    await _plugin.cancel(_idForEvent(eventId));
  }

  int _idForEvent(String eventId) =>
      (eventId.hashCode.abs() % 2147483647) + 1000000;

  DateTime? _resolveAlarmTime(EventModel event) {
    switch (event.alarmOffset) {
      case '5min':
        return event.dateTime.subtract(const Duration(minutes: 5));
      case '10min':
        return event.dateTime.subtract(const Duration(minutes: 10));
      case '30min':
        return event.dateTime.subtract(const Duration(minutes: 30));
      case 'custom':
        return event.alarmCustomTime;
      default:
        return event.dateTime.subtract(const Duration(minutes: 30));
    }
  }

  String _offsetLabel(String offset) {
    switch (offset) {
      case '5min':
        return 'Starting in 5 minutes';
      case '10min':
        return 'Starting in 10 minutes';
      case '30min':
        return 'Starting in 30 minutes';
      case 'custom':
        return 'Your alarm is going off';
      default:
        return 'Event starting soon';
    }
  }
}
