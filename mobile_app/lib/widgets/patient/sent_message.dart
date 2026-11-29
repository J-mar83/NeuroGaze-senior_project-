import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';

/// رسالة "تم الإرسال" اللي بتظهر للمريض بعد أي أمر
class SentMessage extends StatelessWidget {
  final String title; // اسم الأمر اللي اتبعت

  const SentMessage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 72),
          const SizedBox(height: 12),
          Text(
            LocaleKeys.patientScreen_sent.tr(),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(title, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
