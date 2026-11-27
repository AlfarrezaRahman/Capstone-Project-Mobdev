import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const String _themeKey = 'is_dark_mode';
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  static Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;
    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggleTheme() async {
    final isCurrentlyDark = themeNotifier.value == ThemeMode.dark;
    final nextMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    themeNotifier.value = nextMode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, nextMode == ThemeMode.dark);
  }
}