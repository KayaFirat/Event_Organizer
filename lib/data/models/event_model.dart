class EventModel {
  final String? id;
  final String title;
  final String? description;
  final String? location;
  final DateTime dateTime;
  final bool isRepetitive;
  final String repeatType; // 'once' | 'daily' | 'weekly' | 'monthly' | 'custom'
  final List<int> customDays; // 0=Mon … 6=Sun, used when repeatType == 'custom'
  final bool notificationEnabled;
  final bool alarmEnabled;
  final String alarmOffset; // '5min' | '10min' | '30min' | 'custom'
  final DateTime? alarmCustomTime;

  const EventModel({
    this.id,
    required this.title,
    this.description,
    this.location,
    required this.dateTime,
    this.isRepetitive = false,
    this.repeatType = 'once',
    this.customDays = const [],
    this.notificationEnabled = true,
    this.alarmEnabled = false,
    this.alarmOffset = '30min',
    this.alarmCustomTime,
  });

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? dateTime,
    bool? isRepetitive,
    String? repeatType,
    List<int>? customDays,
    bool? notificationEnabled,
    bool? alarmEnabled,
    String? alarmOffset,
    DateTime? alarmCustomTime,
  }) => EventModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    location: location ?? this.location,
    dateTime: dateTime ?? this.dateTime,
    isRepetitive: isRepetitive ?? this.isRepetitive,
    repeatType: repeatType ?? this.repeatType,
    customDays: customDays ?? this.customDays,
    notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    alarmEnabled: alarmEnabled ?? this.alarmEnabled,
    alarmOffset: alarmOffset ?? this.alarmOffset,
    alarmCustomTime: alarmCustomTime ?? this.alarmCustomTime,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'location': location,
    'dateTime': dateTime.toIso8601String(),
    'isRepetitive': isRepetitive ? 1 : 0,
    'repeatType': repeatType,
    'customDays': customDays.join(','),
    'notificationEnabled': notificationEnabled ? 1 : 0,
    'alarmEnabled': alarmEnabled ? 1 : 0,
    'alarmOffset': alarmOffset,
    'alarmCustomTime': alarmCustomTime?.toIso8601String(),
  };

  factory EventModel.fromMap(Map<String, dynamic> m) => EventModel(
    id: m['id'] as String?,
    title: m['title'] as String,
    description: m['description'] as String?,
    location: m['location'] as String?,
    dateTime: DateTime.parse(m['dateTime'] as String),
    isRepetitive: (m['isRepetitive'] as int) == 1,
    repeatType: m['repeatType'] as String,
    customDays: (m['customDays'] as String).isEmpty
        ? []
        : (m['customDays'] as String).split(',').map(int.parse).toList(),
    notificationEnabled: (m['notificationEnabled'] as int) == 1,
    alarmEnabled: (m['alarmEnabled'] as int) == 1,
    alarmOffset: m['alarmOffset'] as String,
    alarmCustomTime: m['alarmCustomTime'] != null
        ? DateTime.parse(m['alarmCustomTime'] as String)
        : null,
  );
}
