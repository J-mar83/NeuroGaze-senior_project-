import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/data/app_settings.dart';
import 'package:mobile_app/data/device_session.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient_settings.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/themes/colors_app.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

class PatientSettingsScreen extends StatefulWidget {
  const PatientSettingsScreen({super.key});

  @override
  State<PatientSettingsScreen> createState() =>_PatientSettingsScreenState();
}

class _PatientSettingsScreenState extends State<PatientSettingsScreen>  with OrientationAware {
  @override
  ScreenOrientation get orientation => ScreenOrientation.portrait;
  PatientSettings settings = const PatientSettings();

  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
        content: Text(LocaleKeys.SettingsPatient_descripte.tr()),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: Text(LocaleKeys.SettingsPatient_cancel.tr()),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
          ),
        ],
      ),
    );

    if (ok == true && context.mounted) {
      await DeviceSession.clear();

      if (!context.mounted) return;

      context.goNamed(AppRoutes.chooseScreen);
    }
  }

  void _updateSettings({
    int? dwellSeconds,
    int? emergencyDwellSeconds,
    int? emergencyCancelSeconds,
  }) {
    setState(() {
      settings = PatientSettings(
        dwellSeconds:
            dwellSeconds ?? settings.dwellSeconds,
        emergencyDwellSeconds:
            emergencyDwellSeconds ??
                settings.emergencyDwellSeconds,
        emergencyCancelSeconds:
            emergencyCancelSeconds ??
                settings.emergencyCancelSeconds,
      );
    });
  }

  Widget _buildDurationSetting({
    required String title,
    required String description,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const HeightSpacing(height: 4),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const HeightSpacing(height: 8),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: value.toDouble().clamp(
                    min.toDouble(),
                    max.toDouble(),
                  ),
                  min: min.toDouble(),
                  max: max.toDouble(),
                  divisions: max - min,
                  label: '$value sec',
                  onChanged: (newValue) =>
                      onChanged(newValue.round()),
                ),
              ),
              Text(
                '$value s',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
      children: [
        Text(LocaleKeys.SettingsPatient_title.tr(),
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const HeightSpacing(height: 16),

        // Patient Information
        Card(
          child: Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                ),
                title: Text("jasmin Abdalla"),
                subtitle:Text(LocaleKeys.SettingsPatient_type.tr()),
              ),
            ],
          ),
        ),

        const HeightSpacing(height: 16),

        // Eye Tracking Settings
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: Text(LocaleKeys.SettingsPatient_Eye.tr()),
              ),

              const Divider(height: 1),

              _buildDurationSetting(
                title:LocaleKeys.SettingsPatient_titleEye.tr(),
                description:LocaleKeys.SettingsPatient_descriptionDwell.tr(),
                value: settings.dwellSeconds,
                min: 1,
                max: 5,
                onChanged: (value) {
                  _updateSettings(dwellSeconds: value);
                },
              ),

              const Divider(height: 1),

              _buildDurationSetting(
                title: LocaleKeys.SettingsPatient_titleEmergency.tr(),
                description:LocaleKeys.SettingsPatient_descripteEmergency.tr(),
                value: settings.emergencyDwellSeconds,
                min: 2,
                max: 7,
                onChanged: (value) {
                  _updateSettings(
                    emergencyDwellSeconds: value,
                  );
                },
              ),

              const Divider(height: 1),

              _buildDurationSetting(
                title:LocaleKeys.SettingsPatient_titleEmergencyCancel.tr(),
                description:LocaleKeys.SettingsPatient_descripteEmergencyCancel.tr(),
                value: settings.effectiveCancelSeconds,
                min: 4,
                max: 10,
                onChanged: (value) {
                  _updateSettings(
                    emergencyCancelSeconds: value,
                  );
                },
              ),
            ],
          ),
        ),

        const HeightSpacing(height: 16),

        // Appearance Settings
        Card(
          child: Column(
            children: [
              ValueListenableBuilder<ThemeMode>(
                valueListenable: AppSettings.themeMode,
                builder: (context, mode, _) => SwitchListTile(
                  secondary: const Icon(
                    Icons.dark_mode_outlined,
                  ),
                  title:Text(LocaleKeys.SettingsPatient_dark.tr()),
                  value: mode == ThemeMode.dark,
                  onChanged: (isDark) {
                    AppSettings.setThemeMode(
                      isDark
                          ? ThemeMode.dark
                          : ThemeMode.light,
                    );
                  },
                ),
              ),

              const Divider(height: 1),

              ListTile(
                leading: const Icon(Icons.language),
                title: Text(LocaleKeys.SettingsPatient_language.tr()),
                trailing: SegmentedButton<String>(
                  segments:[
                    ButtonSegment(
                      value: 'en',
                      label: Text(LocaleKeys.SettingsPatient_english.tr()),
                    ),
                    ButtonSegment(
                      value: 'ar',
                      label: Text(LocaleKeys.SettingsPatient_arabic.tr()),
                    ),
                  ],
                  selected: {
                    context.locale.languageCode,
                  },
                  onSelectionChanged: (selection) {
                    context.setLocale(
                      Locale(selection.first),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        const HeightSpacing(height: 24),

        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
          icon: const Icon(Icons.logout),
          label:Text(LocaleKeys.SettingsPatient_logoutButton.tr()),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.emergency,
            side: const BorderSide(
              color: AppColors.emergency,
            ),
          ),
        ),
      ],
      )
    )
    );
  }
}
