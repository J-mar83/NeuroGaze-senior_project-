import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mobile_app/data/app_settings.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/patient_settings.dart';
import 'package:mobile_app/services/command_photo_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommandsStore extends ChangeNotifier {
  CommandsStore._(); // constructor خاص: محدش يعمل نسخة تانية
  static final CommandsStore instance = CommandsStore._(); // النسخة الوحيدة

  static const String _commandsKey = 'commands_v1';
  static const String _usageKey = 'command_usage_v1';

  // ===================================================================
  // إعدادات المريض
  // ===================================================================

  PatientSettings _settings = const PatientSettings();
  PatientSettings get settings => _settings;

  /// بيغيّر الإعدادات في الذاكرة بس (من غير حفظ).
  void updateSettings(PatientSettings newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  /// بيغيّر الإعدادات + يحفظها على الجهاز (زرار Save في شاشة الإعدادات).
  Future<void> saveSettings(PatientSettings newSettings) async {
    updateSettings(newSettings);
    await AppSettings.savePatientSettings(newSettings);
  }

  /// مرة واحدة في main() بعد AppSettings.load()
  void loadSettingsFromAppSettings() {
    _settings = AppSettings.patientSettings;
    notifyListeners();
  }

  // ===================================================================
  // الأوامر (C2)
  // ===================================================================

  /// الأوامر الأساسية (أول مرة التطبيق يفتح، أو لو مفيش حاجة محفوظة)
  static const List<Command> _defaults = [
    // NEEDS
    Command(id: 'water', category: CommandType.needs, iconKey: 'water', titleKey: 'commands.water', order: 1),
    Command(id: 'food', category: CommandType.needs, iconKey: 'food', titleKey: 'commands.food', order: 2),
    Command(id: 'toilet', category: CommandType.needs, iconKey: 'toilet', titleKey: 'commands.toilet', order: 3),
    Command(id: 'shawer', category: CommandType.needs, iconKey: 'shawer', titleKey: 'commands.shawer', order: 4),
    // CARE
    Command(id: 'medicine', category: CommandType.care, iconKey: 'medicine', titleKey: 'commands.medicine', order: 1),
    Command(id: 'pain', category: CommandType.care, iconKey: 'pain', titleKey: 'commands.pain', order: 2),
    Command(id: 'doctor', category: CommandType.care, iconKey: 'doctor', titleKey: 'commands.doctor', order: 3),
    // COMFORT
    Command(id: 'pillow', category: CommandType.comfort, iconKey: 'pillow', titleKey: 'commands.pillow', order: 1),
    Command(id: 'blanket', category: CommandType.comfort, iconKey: 'blanket', titleKey: 'commands.blanket', order: 2),
    Command(id: 'light', category: CommandType.comfort, iconKey: 'light', titleKey: 'commands.light', order: 3),
    // TALK
    Command(id: 'yes', category: CommandType.talk, iconKey: 'yes', titleKey: 'commands.yes', order: 1),
    Command(id: 'no', category: CommandType.talk, iconKey: 'no', titleKey: 'commands.no', order: 2),
    Command(id: 'thanks', category: CommandType.talk, iconKey: 'thanks', titleKey: 'commands.thanks', order: 3),
  ];

  List<Command> _commands = List.of(_defaults);

  /// الفئات اللي بتظهر للمريض (من غير Emergency لأنه زرار ثابت)
  static const List<CommandType> categories = [
    CommandType.needs,
    CommandType.care,
    CommandType.comfort,
    CommandType.talk,
  ];

  /// كل أوامر الفئة (حتى المخفية) مرتبة → لشاشة إدارة الأوامر
  List<Command> allIn(CommandType category) {
    final list = _commands.where((c) => c.category == category).toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  /// الأوامر الظاهرة بس في الفئة → لشاشة المريض
  List<Command> enabledIn(CommandType category) =>
      allIn(category).where((c) => c.enabled).toList();

  /// إضافة أمر جديد (بيتحط في آخر الفئة)
  Future<void> addCustom({
    required CommandType category,
    required String titleAr,
    required String titleEn,
    required String iconKey,
  }) async {
    final inCategory = allIn(category);
    final nextOrder = inCategory.isEmpty ? 1 : inCategory.last.order + 1;

    _commands.add(
      Command(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        category: category,
        iconKey: iconKey,
        titleAr: titleAr,
        titleEn: titleEn,
        order: nextOrder,
      ),
    );
    await _saveCommands();
  }

  /// إخفاء / إظهار أي أمر
  Future<void> setEnabled(String id, bool enabled) async {
    _commands = [
      for (final c in _commands) c.id == id ? c.copyWith(enabled: enabled) : c,
    ];
    await _saveCommands();
  }

  /// مسح أمر: الأوامر المخصصة بس (الأساسية بتتخفى، ما بتتمسحش)
  Future<void> deleteCustom(String id) async {
    // لو الأمر صورته من الجهاز، نمسح الصورة كمان
    final command = _commands.where((c) => c.id == id && c.isCustom).firstOrNull;
    if (command != null) await CommandPhotoService.delete(command.iconKey);

    _commands.removeWhere((c) => c.id == id && c.isCustom);
    _usage.remove(id);
    await _saveCommands();
    await _saveUsage();
  }

  // ===================================================================
  // الإحصائيات + الترتيب المقترح (C3)
  // ===================================================================

  /// عدد مرات استخدام كل أمر: {'water': 12, 'pain': 3, ...}
  Map<String, int> _usage = {};

  int usageOf(String commandId) => _usage[commandId] ?? 0;

  /// مجموع الاستخدام في فئة (لو صفر، مفيش اقتراح)
  int totalUsageIn(CommandType category) =>
      allIn(category).fold(0, (sum, c) => sum + usageOf(c.id));

  /// بننادي عليها كل ما المريض يبعت أمر
  Future<void> recordUsage(String commandId) async {
    _usage[commandId] = usageOf(commandId) + 1;
    notifyListeners();
    await _saveUsage();
  }

  /// الترتيب المقترح: الأكثر استخداماً الأول.
  /// لو اتنين ليهم نفس العدد، بيفضلوا بترتيبهم الحالي.
  List<Command> suggestedOrder(CommandType category) {
    final current = allIn(category);
    final suggested = List.of(current);
    suggested.sort((a, b) {
      final byUsage = usageOf(b.id).compareTo(usageOf(a.id));
      if (byUsage != 0) return byUsage;
      return current.indexOf(a).compareTo(current.indexOf(b));
    });
    return suggested;
  }

  /// فيه اقتراح مختلف عن الترتيب الحالي؟
  bool hasSuggestion(CommandType category) {
    if (totalUsageIn(category) == 0) return false;
    final current = allIn(category).map((c) => c.id).toList();
    final suggested = suggestedOrder(category).map((c) => c.id).toList();
    return !listEquals(current, suggested);
  }

  /// زرار "طبّق الترتيب المقترح" (الترتيب ما بيتغيرش غير بيه)
  Future<void> applySuggestedOrder(CommandType category) async {
    final suggested = suggestedOrder(category);
    final newOrder = {
      for (var i = 0; i < suggested.length; i++) suggested[i].id: i + 1,
    };
    _commands = [
      for (final c in _commands)
        newOrder.containsKey(c.id) ? c.copyWith(order: newOrder[c.id]) : c,
    ];
    await _saveCommands();
  }

  /// تصفير إحصائيات فئة
  Future<void> resetUsage(CommandType category) async {
    for (final c in allIn(category)) {
      _usage.remove(c.id);
    }
    notifyListeners();
    await _saveUsage();
  }

  // ===================================================================
  // الحفظ والتحميل (shared_preferences)
  // ===================================================================

  /// مرة واحدة في main()
  Future<void> loadCommands() async {
    final prefs = await SharedPreferences.getInstance();

    final savedCommands = prefs.getString(_commandsKey);
    if (savedCommands != null) {
      final list = jsonDecode(savedCommands) as List;
      _commands = list
          .map((e) => Command.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final savedUsage = prefs.getString(_usageKey);
    if (savedUsage != null) {
      final map = jsonDecode(savedUsage) as Map<String, dynamic>;
      _usage = map.map((key, value) => MapEntry(key, value as int));
    }

    notifyListeners();
  }

  Future<void> _saveCommands() async {
    notifyListeners(); // الشاشات تتحدث الأول
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _commandsKey,
      jsonEncode(_commands.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> _saveUsage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usageKey, jsonEncode(_usage));
  }
}
