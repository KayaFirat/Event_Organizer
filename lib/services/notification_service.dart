import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../data/models/event_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: iOS),
    );
  }

  Future<void> scheduleForEvent(EventModel event) async {
    final hash = event.id.hashCode;

    await _scheduleAt(
      id: hash,
      title: 'Tomorrow: ${event.title}',
      body: event.description ?? 'Tap to view',
      scheduledAt: event.dateTime.subtract(const Duration(days: 1)),
    );

    await _scheduleAt(
      id: hash + 1,
      title: 'In 30 min: ${event.title}',
      body: event.description ?? 'Starting soon',
      scheduledAt: event.dateTime.subtract(const Duration(minutes: 30)),
    );
  }

  Future<void> _scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    if (scheduledAt.isBefore(DateTime.now())) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'events_channel',
        'Event Reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledAt, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancel(String eventId) async {
    final hash = eventId.hashCode;
    await _plugin.cancel(hash);
    await _plugin.cancel(hash + 1);
  }
}
