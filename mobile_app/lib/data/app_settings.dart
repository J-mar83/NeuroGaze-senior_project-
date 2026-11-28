import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  // Theme
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);

  // Dwell duration
  static final ValueNotifier<int> dwellSeconds =  ValueNotifier(2);

  static const String _themeKey = 'theme_mode';
  static const String _dwellKey = 'dwell_seconds';

  // Load saved settings
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Load theme
    final savedTheme = prefs.getString(_themeKey);
    themeMode.value = savedTheme == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;

    // Load dwell
    dwellSeconds.value = prefs.getInt(_dwellKey) ?? 2;
  }

  // Save theme
  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  // Save dwell duration
  static Future<void> setDwellSeconds(int seconds) async {
    dwellSeconds.value = seconds;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dwellKey, seconds);
  }
}
