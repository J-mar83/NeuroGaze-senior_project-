import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

/// كارت الترتيب المقترح (C3):
/// بيظهر بس لو ترتيب "الأكثر استخداماً" مختلف عن الترتيب الحالي.
/// الترتيب ما بيتغيرش غير لما المرافق يدوس "تطبيق".
class SuggestedOrderCard extends StatelessWidget {
  final List<Command> suggested;
  final VoidCallback onApply;

  const SuggestedOrderCard({
    super.key,
    required this.suggested,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.locale.languageCode;

    // "ماء ← ألم ← أكل" (أول 4 بس عشان السطر ما يطولش)
    final preview = suggested.take(4).map((c) => c.titleFor(lang)).join('  ←  ');

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_graph, color: theme.colorScheme.primary),
                const WidthSpacing(width: 8),
                Expanded(
                  child: Text(
                    LocaleKeys.manageCommands_suggestedTitle.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const HeightSpacing(height: 6),
            Text(
              LocaleKeys.manageCommands_suggestedBody.tr(),
              style: theme.textTheme.bodySmall,
            ),
            const HeightSpacing(height: 10),
            Text(preview, style: theme.textTheme.bodyMedium),
            const HeightSpacing(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                onPressed: onApply,
                icon: const Icon(Icons.sort),
                label: Text(LocaleKeys.manageCommands_apply.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
