import 'package:flutter/material.dart';
import 'package:mobile_app/models/patient_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات بتتحفظ على الجهاز (shared_preferences)
/// وبتفضل موجودة حتى بعد ما التطبيق يتقفل.
class AppSettings {
  // ---------- Keys ----------
  static const String _themeKey = 'theme_mode';
  static const String _dwellKey = 'dwell_seconds';
  static const String _emergencyDwellKey = 'emergency_dwell_seconds';
  static const String _emergencyCancelKey = 'emergency_cancel_seconds';

  // ---------- Theme ----------
  // أي حد يغيّر القيمة دي، التطبيق كله بيتحدث
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier(ThemeMode.light);

  // ---------- Patient timing ----------
  // القيم الافتراضية جاية من PatientSettings نفسه (2 / 3 / 5)
  static final ValueNotifier<int> dwellSeconds =
      ValueNotifier(const PatientSettings().dwellSeconds);
  static final ValueNotifier<int> emergencyDwellSeconds =
      ValueNotifier(const PatientSettings().emergencyDwellSeconds);
  static final ValueNotifier<int> emergencyCancelSeconds =
      ValueNotifier(const PatientSettings().emergencyCancelSeconds);

  /// التلات أرقام مجمّعين في PatientSettings واحد
  static PatientSettings get patientSettings => PatientSettings(
        dwellSeconds: dwellSeconds.value,
        emergencyDwellSeconds: emergencyDwellSeconds.value,
        emergencyCancelSeconds: emergencyCancelSeconds.value,
      );

  // ---------- Load (مرة واحدة في main) ----------
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    const defaults = PatientSettings();

    // Theme
    final savedTheme = prefs.getString(_themeKey);
    themeMode.value =
        savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light;

    // Timing: لو مفيش قيمة محفوظة، ناخد الـ default
    dwellSeconds.value =
        prefs.getInt(_dwellKey) ?? defaults.dwellSeconds;
    emergencyDwellSeconds.value =
        prefs.getInt(_emergencyDwellKey) ?? defaults.emergencyDwellSeconds;
    emergencyCancelSeconds.value =
        prefs.getInt(_emergencyCancelKey) ?? defaults.emergencyCancelSeconds;
  }

  // ---------- Save theme ----------
  static Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  // ---------- Save timing (التلات أرقام مرة واحدة) ----------
  static Future<void> savePatientSettings(PatientSettings settings) async {
    dwellSeconds.value = settings.dwellSeconds;
    emergencyDwellSeconds.value = settings.emergencyDwellSeconds;
    emergencyCancelSeconds.value = settings.emergencyCancelSeconds;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dwellKey, settings.dwellSeconds);
    await prefs.setInt(_emergencyDwellKey, settings.emergencyDwellSeconds);
    await prefs.setInt(_emergencyCancelKey, settings.emergencyCancelSeconds);
  }
}