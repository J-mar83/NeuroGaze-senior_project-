import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/models/command_icons.dart';

/// سطر أمر واحد في شاشة إدارة الأوامر:
/// أيقونة + اسم + عدد مرات الاستخدام + سويتش إظهار/إخفاء + مسح (للمخصص بس)
class CommandManageTile extends StatelessWidget {
  final Command command;
  final int usage;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback? onDelete; // null للأوامر الأساسية

  const CommandManageTile({
    super.key,
    required this.command,
    required this.usage,
    required this.onEnabledChanged,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = command.titleFor(context.locale.languageCode);

    // سطر صغير تحت الاسم: "استُخدم 5 مرات · مخصص"
    final details = [
      LocaleKeys.manageCommands_usedTimes.tr(args: ['$usage']),
      if (command.isCustom) LocaleKeys.manageCommands_custom.tr(),
      if (!command.enabled) LocaleKeys.manageCommands_hidden.tr(),
    ].join(' · ');

    return Card(
      child: Opacity(
        opacity: command.enabled ? 1 : 0.5, // المخفي باهت
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image(
              image: commandImage(command.iconKey),
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
          title: Text(title, style: theme.textTheme.titleMedium),
          subtitle: Text(details, style: theme.textTheme.bodySmall),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onDelete != null)
                IconButton(
                  tooltip: LocaleKeys.manageCommands_delete.tr(),
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  onPressed: onDelete,
                ),
              Switch(
                value: command.enabled,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
