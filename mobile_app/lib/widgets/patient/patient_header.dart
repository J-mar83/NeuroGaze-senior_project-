import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/themes/assets_app.dart';

/// الصف اللي فوق في شاشة المريض: اللوجو + اسم الصفحة ورقمها + قائمة المرافق.
class PatientHeader extends StatelessWidget {
  final String title;
  final int page;
  final int pageCount;
  final VoidCallback onLogoLongPress;
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onManageCommands;

  const PatientHeader({
    super.key,
    required this.title,
    required this.page,
    required this.pageCount,
    required this.onLogoLongPress,
    required this.onProfile,
    required this.onSettings,
    required this.onManageCommands,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onLongPress: onLogoLongPress,
          child: Image.asset(AssetsApp.logo, width: 50, height: 50),
        ),
        Row(
          children: [
            Text(
              '$title  ${page + 1}/$pageCount',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(width: 12),
            _CompanionMenu(
              onProfile: onProfile,
              onSettings: onSettings,
              onManageCommands: onManageCommands,
            ),
          ],
        ),
      ],
    );
  }
}

/// قائمة ☰ (المرافق بيفتحها بالـ tap)
class _CompanionMenu extends StatelessWidget {
  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onManageCommands;

  const _CompanionMenu({
    required this.onProfile,
    required this.onSettings,
    required this.onManageCommands,
  });

  // keys ثابتة بدل النص المترجم (النص بيتغير مع اللغة)
  static const _profile = 'profile';
  static const _settings = 'settings';
  static const _commands = 'commands';

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu, size: 30),
      tooltip: LocaleKeys.basicCommandsScreen_menu.tr(),
      onSelected: (value) {
        if (value == _profile) onProfile();
        if (value == _settings) onSettings();
        if (value == _commands) onManageCommands();
      },
      itemBuilder: (context) => [
        _item(_profile, Icons.person_outline,
            LocaleKeys.basicCommandsScreen_profile.tr()),
        _item(_commands, Icons.grid_view_outlined,
            LocaleKeys.basicCommandsScreen_manageCommands.tr()),
        _item(_settings, Icons.settings_outlined,
            LocaleKeys.basicCommandsScreen_setting.tr()),
      ],
    );
  }

  PopupMenuItem<String> _item(String value, IconData icon, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}
