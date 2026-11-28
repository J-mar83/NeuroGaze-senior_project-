import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/data/app_settings.dart';
import 'package:mobile_app/data/commands_store.dart';
import 'package:mobile_app/data/device_session.dart';
import 'package:mobile_app/data/fake_data.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/models/patient_settings.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/themes/colors_app.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

/// إعدادات المريض: على جهاز المريض، والمرافق هو اللي بيتعامل معاها (tap عادي).
class PatientSettingsScreen extends StatefulWidget {
  const PatientSettingsScreen({super.key});

  @override
  State<PatientSettingsScreen> createState() => _PatientSettingsScreenState();
}

class _PatientSettingsScreenState extends State<PatientSettingsScreen>
    with OrientationAware {
  @override
  ScreenOrientation get orientation => ScreenOrientation.portrait;

  // ---------- حدود الأرقام ----------
  static const int _minDwell = 1;
  static const int _maxDwell = 5;
  static const int _maxEmergencyDwell = 8;
  static const int _maxCancel = 12;

  /// القيم المحفوظة وقت ما الشاشة اتفتحت (عشان نعرف لو فيه تغيير)
  late PatientSettings _saved;

  /// القيم اللي المرافق بيعدّلها دلوقتي (لسه ما اتحفظتش)
  late PatientSettings _settings;

  /// المريض بتاع الجهاز ده (مؤقتاً من FakeData لحد الباك إند)
  Patient? _patient;

  @override
  void initState() {
    super.initState();
    // نبدأ من القيم المحفوظة، مش من الـ defaults
    _saved = CommandsStore.instance.settings;
    _settings = _saved;
    _patient = FakeData.patients
        .where((p) => p.id == DeviceSession.patientId)
        .firstOrNull;
  }

  /// فيه تغيير لسه ما اتحفظش؟
  bool get _hasChanges =>
      _settings.dwellSeconds != _saved.dwellSeconds ||
      _settings.emergencyDwellSeconds != _saved.emergencyDwellSeconds ||
      _settings.emergencyCancelSeconds != _saved.emergencyCancelSeconds;

  // ---------- تعديل القيم + القواعد ----------

  void _updateSettings({
    int? dwellSeconds,
    int? emergencyDwellSeconds,
    int? emergencyCancelSeconds,
  }) {
    final dwell = dwellSeconds ?? _settings.dwellSeconds;
    var emergency = emergencyDwellSeconds ?? _settings.emergencyDwellSeconds;
    var cancel = emergencyCancelSeconds ?? _settings.emergencyCancelSeconds;

    // قاعدة 1: الطوارئ لازم تبقى أطول من الزرار العادي بثانية على الأقل
    if (emergency < dwell + 1) emergency = dwell + 1;

    // قاعدة 2: مهلة الإلغاء لازم تكفي المريض يبص على "إلغاء" (dwell + 3)
    if (cancel < dwell + 3) cancel = dwell + 3;

    setState(() {
      _settings = PatientSettings(
        dwellSeconds: dwell,
        emergencyDwellSeconds: emergency,
        emergencyCancelSeconds: cancel,
      );
    });
  }

  Future<void> _save() async {
    await CommandsStore.instance.saveSettings(_settings);
    if (!mounted) return;
    setState(() => _saved = _settings);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(LocaleKeys.SettingsPatient_saved.tr()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _resetToDefaults() {
    final defaults = const PatientSettings();
    _updateSettings(
      dwellSeconds: defaults.dwellSeconds,
      emergencyDwellSeconds: defaults.emergencyDwellSeconds,
      emergencyCancelSeconds: defaults.emergencyCancelSeconds,
    );
  }

  // ---------- Dialogs ----------

  /// لو المرافق خارج من غير ما يحفظ
  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(LocaleKeys.SettingsPatient_unsavedTitle.tr()),
        content: Text(LocaleKeys.SettingsPatient_unsavedBody.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(LocaleKeys.SettingsPatient_cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(LocaleKeys.SettingsPatient_discard.tr()),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
        content: Text(LocaleKeys.SettingsPatient_descripte.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(LocaleKeys.SettingsPatient_cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await DeviceSession.clear();
      if (!mounted) return;
      context.goNamed(AppRoutes.chooseScreen);
    }
  }

  // ---------- أجزاء الشاشة ----------

  Widget _buildDurationSetting({
    required String title,
    required String description,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final seconds = LocaleKeys.SettingsPatient_seconds.tr();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const HeightSpacing(height: 4),
          Text(description, style: textTheme.bodySmall),
          const HeightSpacing(height: 8),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: value.clamp(min, max).toDouble(),
                  min: min.toDouble(),
                  max: max.toDouble(),
                  divisions: max - min,
                  label: '$value $seconds',
                  onChanged: (newValue) => onChanged(newValue.round()),
                ),
              ),
              Text('$value $seconds', style: textTheme.titleMedium),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard() {
    final name = _patient?.name ?? '';
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0] : '?')),
        title: Text(name),
        subtitle: Text(LocaleKeys.SettingsPatient_type.tr()),
      ),
    );
  }

  Widget _buildEyeTrackingCard() {
    final dwell = _settings.dwellSeconds;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.visibility_outlined),
            title: Text(LocaleKeys.SettingsPatient_Eye.tr()),
          ),
          const Divider(height: 1),

          // 1) مدة الزرار العادي
          _buildDurationSetting(
            title: LocaleKeys.SettingsPatient_titleEye.tr(),
            description: LocaleKeys.SettingsPatient_descriptionDwell.tr(),
            value: dwell,
            min: _minDwell,
            max: _maxDwell,
            onChanged: (value) => _updateSettings(dwellSeconds: value),
          ),
          const Divider(height: 1),

          // 2) مدة الطوارئ: أقل قيمة = dwell + 1
          _buildDurationSetting(
            title: LocaleKeys.SettingsPatient_titleEmergency.tr(),
            description: LocaleKeys.SettingsPatient_descripteEmergency.tr(),
            value: _settings.emergencyDwellSeconds,
            min: dwell + 1,
            max: _maxEmergencyDwell,
            onChanged: (value) => _updateSettings(emergencyDwellSeconds: value),
          ),
          const Divider(height: 1),

          // 3) مهلة إلغاء الطوارئ: أقل قيمة = dwell + 3
          _buildDurationSetting(
            title: LocaleKeys.SettingsPatient_titleEmergencyCancel.tr(),
            description:
                LocaleKeys.SettingsPatient_descripteEmergencyCancel.tr(),
            value: _settings.effectiveCancelSeconds,
            min: dwell + 3,
            max: _maxCancel,
            onChanged: (value) =>
                _updateSettings(emergencyCancelSeconds: value),
          ),

          // Reset + Save
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: _resetToDefaults,
                  icon: const Icon(Icons.restart_alt),
                  label: Text(LocaleKeys.SettingsPatient_reset.tr()),
                ),
                const Spacer(),
                FilledButton.icon(
                  // الزرار مقفول لو مفيش تغيير
                  onPressed: _hasChanges ? _save : null,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(LocaleKeys.SettingsPatient_save.tr()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceCard() {
    return Card(
      child: Column(
        children: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: AppSettings.themeMode,
            builder: (context, mode, _) => SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(LocaleKeys.SettingsPatient_dark.tr()),
              value: mode == ThemeMode.dark,
              onChanged: (isDark) => AppSettings.setThemeMode(
                isDark ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(LocaleKeys.SettingsPatient_language.tr()),
            trailing: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: Text(LocaleKeys.SettingsPatient_english.tr()),
                ),
                ButtonSegment(
                  value: 'ar',
                  label: Text(LocaleKeys.SettingsPatient_arabic.tr()),
                ),
              ],
              selected: {context.locale.languageCode},
              onSelectionChanged: (selection) =>
                  context.setLocale(Locale(selection.first)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // PopScope: لو فيه تغيير ما اتحفظش، نسأل قبل ما نخرج
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) {
          setState(() => _settings = _saved); // نرجّع القيم القديمة
          // ignore: use_build_context_synchronously
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.SettingsPatient_title.tr())),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildPatientCard(),
              const HeightSpacing(height: 16),
              _buildEyeTrackingCard(),
              const HeightSpacing(height: 16),
              _buildAppearanceCard(),
              const HeightSpacing(height: 24),
              OutlinedButton.icon(
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout),
                label: Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.emergency,
                  side: const BorderSide(color: AppColors.emergency),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
