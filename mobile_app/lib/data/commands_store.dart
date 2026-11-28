import 'package:flutter/foundation.dart';
import 'package:mobile_app/data/app_settings.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/patient_settings.dart';

class CommandsStore extends ChangeNotifier {
  CommandsStore._(); // constructor خاص: محدش يعمل نسخة تانية
  static final CommandsStore instance = CommandsStore._(); // النسخة الوحيدة

  // ---------- إعدادات المريض ----------

  /// الإعدادات الحالية (dwell / emergency dwell / cancel).
  /// شاشة المريض بتسمع للـ store، فأي تغيير بيوصلها على طول.
  PatientSettings _settings = const PatientSettings();
  PatientSettings get settings => _settings;

  /// بيغيّر الإعدادات في الذاكرة بس (من غير حفظ).
  void updateSettings(PatientSettings newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  /// بيغيّر الإعدادات + يحفظها على الجهاز.
  /// دي اللي شاشة الإعدادات هتناديها لما المرافق يدوس Save.
  Future<void> saveSettings(PatientSettings newSettings) async {
    updateSettings(newSettings); // 1) شاشة المريض تتحدث فوراً
    await AppSettings.savePatientSettings(newSettings); // 2) يتحفظ
  }

  /// بننادي عليها مرة واحدة في main() بعد AppSettings.load()
  /// عشان الـ store ياخد التلات أرقام المحفوظة.
  void loadSettingsFromAppSettings() {
    _settings = AppSettings.patientSettings;
    notifyListeners();
  }

  // ---------- الأوامر ----------

  final List<Command> _commands = [
    // NEEDS
    const Command(
      id: 'water',
      category: CommandType.needs,
      iconKey: 'water',
      titleKey: 'commands.water',
      order: 1,
    ),
    const Command(
      id: 'food',
      category: CommandType.needs,
      iconKey: 'food',
      titleKey: 'commands.food',
      order: 2,
    ),
    const Command(
      id: 'toilet',
      category: CommandType.needs,
      iconKey: 'toilet',
      titleKey: 'commands.toilet',
      order: 3,
    ),
    const Command(
      id: 'shawer',
      category: CommandType.needs,
      iconKey: 'shawer',
      titleKey: 'commands.shawer',
      order: 4,
    ),

    // CARE
    const Command(
      id: 'medicine',
      category: CommandType.care,
      iconKey: 'medicine',
      titleKey: 'commands.medicine',
      order: 1,
    ),
    const Command(
      id: 'pain',
      category: CommandType.care,
      iconKey: 'pain',
      titleKey: 'commands.pain',
      order: 2,
    ),
    const Command(
      id: 'doctor',
      category: CommandType.care,
      iconKey: 'doctor',
      titleKey: 'commands.doctor',
      order: 3,
    ),

    // COMFORT
    const Command(
      id: 'pillow',
      category: CommandType.comfort,
      iconKey: 'pillow',
      titleKey: 'commands.pillow',
      order: 1,
    ),
    const Command(
      id: 'blanket',
      category: CommandType.comfort,
      iconKey: 'blanket',
      titleKey: 'commands.blanket',
      order: 2,
    ),
    const Command(
      id: 'light',
      category: CommandType.comfort,
      iconKey: 'light',
      titleKey: 'commands.light',
      order: 3,
    ),

    // TALK
    const Command(
      id: 'yes',
      category: CommandType.talk,
      iconKey: 'yes',
      titleKey: 'commands.yes',
      order: 1,
    ),
    const Command(
      id: 'no',
      category: CommandType.talk,
      iconKey: 'no',
      titleKey: 'commands.no',
      order: 2,
    ),
    const Command(
      id: 'thanks',
      category: CommandType.talk,
      iconKey: 'thanks',
      titleKey: 'commands.thanks',
      order: 3,
    ),
  ];

  /// كل الأوامر المفعّلة مرتبة
  List<Command> get all {
    final commands = _commands.where((c) => c.enabled).toList();
    commands.sort((a, b) => a.order.compareTo(b.order));
    return commands;
  }

  /// الأوامر المفعّلة داخل فئة معينة، بترتيب المرافق
  List<Command> enabledIn(CommandType category) {
    return all.where((c) => c.category == category).toList();
  }

  /// الفئات اللي بتظهر للمريض (من غير Emergency لأنه زرار ثابت)
  static const List<CommandType> categories = [
    CommandType.needs,
    CommandType.care,
    CommandType.comfort,
    CommandType.talk,
  ];
}