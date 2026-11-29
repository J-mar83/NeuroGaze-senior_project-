import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

/// شكل الصندوق الموحد لكل كروت الـ Profile (خلفية + حواف مدورة + border)
BoxDecoration profileBoxDecoration(ThemeData theme, {double radius = 18}) {
  return BoxDecoration(
    color: theme.colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: theme.colorScheme.outlineVariant),
  );
}

/// كارت معلومة واحدة: أيقونة + عنوان + قيمة (زي الاسم أو السن)
class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: profileBoxDecoration(theme),
      child: Row(
        children: [
          Icon(icon, size: 30, color: theme.colorScheme.primary),
          const WidthSpacing(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                const HeightSpacing(height: 6),
                Text(
                  value.isEmpty ? '--' : value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت الملاحظات (بيعمل scroll لو النص طويل)
class NotesCard extends StatelessWidget {
  final String notes;

  const NotesCard({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: profileBoxDecoration(theme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notes, color: theme.colorScheme.primary),
              const WidthSpacing(width: 10),
              Text(
                LocaleKeys.ProfilePatient_notes.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                notes.isEmpty
                    ? LocaleKeys.ProfilePatient_validatenotes.tr()
                    : notes,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت كود الربط مع المرافق + زرار نسخ.
/// (في C4b هنضيف هنا صورة الـ QR)
class LinkCodeCard extends StatelessWidget {
  final String code;

  const LinkCodeCard({super.key, required this.code});

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(LocaleKeys.ProfilePatient_copiedCode.tr())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(Icons.link, color: theme.colorScheme.primary, size: 30),
          const WidthSpacing(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  LocaleKeys.ProfilePatient_linkCode.tr(),
                  style: theme.textTheme.bodySmall,
                ),
                const HeightSpacing(height: 5),
                Text(
                  code,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: LocaleKeys.ProfilePatient_copyCode.tr(),
            onPressed: () => _copy(context),
            icon: const Icon(Icons.copy),
          ),
        ],
      ),
    );
  }
}
