import 'package:flutter/material.dart';

class AppColors {
  static const List<Color> accentOptions = [
    Color(0xFF6C63FF), // violet (default)
    Color(0xFF30D158), // mint green
    Color(0xFF0A84FF), // blue
    Color(0xFFFF9F0A), // amber
    Color(0xFFFF453A), // red
    Color(0xFFFF375F), // pink
    Color(0xFF64D2FF), // cyan
  ];

  static const Map<String, Color> eventTypeColors = {
    'all': Color(0xFF8E8E93),
    'daily': Color(0xFF30D158),
    'weekly': Color(0xFF0A84FF),
    'monthly': Color(0xFFFF9F0A),
    'custom': Color(0xFFFF375F),
    'once': Color(0xFF64D2FF),
  };

  static Color forType(String type) =>
      eventTypeColors[type] ?? const Color(0xFF8E8E93);
}
