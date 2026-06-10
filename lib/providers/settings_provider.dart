import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_colors.dart';

class SettingsProvider extends ChangeNotifier {
  Color _accentColor = AppColors.accentOptions.first;
  Color get accentColor => _accentColor;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt('accentIndex') ?? 0;
    _accentColor = AppColors
        .accentOptions[idx.clamp(0, AppColors.accentOptions.length - 1)];
    notifyListeners();
  }

  Future<void> setAccent(int index) async {
    _accentColor = AppColors.accentOptions[index];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('accentIndex', index);
    notifyListeners();
  }
}
