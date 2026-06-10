import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/database/database_helper.dart';
import '../data/models/event_model.dart';
import '../services/notification_service.dart';
import '../services/alarm_service.dart';

class EventProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  final _uuid = const Uuid();

  List<EventModel> _events = [];
  String _filter =
      'all'; // 'all' | 'once' | 'daily' | 'weekly' | 'monthly' | 'custom'

  List<EventModel> get events => _events;
  String get filter => _filter;

  List<EventModel> get filtered => _filter == 'all'
      ? _events
      : _events.where((e) => e.repeatType == _filter).toList();

  Future<void> loadEvents() async {
    _events = await _db.getAllEvents();
    notifyListeners();
  }

  void setFilter(String f) {
    _filter = f;
    notifyListeners();
  }

  Future<void> addEvent(EventModel e) async {
    final event = e.copyWith(id: _uuid.v4());
    await _db.insertEvent(event);
    if (event.notificationEnabled) {
      await NotificationService.instance.scheduleForEvent(event);
    }
    if (event.alarmEnabled) {
      await AlarmService.instance.scheduleForEvent(event);
    }
    _events.add(event);
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> updateEvent(EventModel e) async {
    await _db.updateEvent(e);
    await NotificationService.instance.cancel(e.id!);
    await AlarmService.instance.cancelForEvent(e.id!);
    if (e.notificationEnabled) {
      await NotificationService.instance.scheduleForEvent(e);
    }
    if (e.alarmEnabled) {
      await AlarmService.instance.scheduleForEvent(e);
    }
    final idx = _events.indexWhere((x) => x.id == e.id);
    if (idx != -1) _events[idx] = e;
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    await _db.deleteEvent(id);
    await NotificationService.instance.cancel(id);
    await AlarmService.instance.cancelForEvent(id);
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
