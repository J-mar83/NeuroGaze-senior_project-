import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';

/// كارت المريض في الـ Dashboard (تطبيق المرافق):
/// الصورة (أو أول حرف) + الاسم + السن.
/// الطلبات بتظهر لما المرافق يدوس على الكارت (صفحة تفاصيل المريض).
class DashboardPatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const DashboardPatientCard({
    super.key,
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imagePath = patient.imagePath;
    final hasImage = imagePath != null && File(imagePath).existsSync();
    final name = patient.name;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الصورة، ولو مفيش صورة: أول حرف من الاسم
              CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.primaryContainer,
                backgroundImage: hasImage ? FileImage(File(imagePath)) : null,
                child: hasImage
                    ? null
                    : Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: theme.textTheme.headlineSmall,
                      ),
              ),
              const SizedBox(height: 12),

              // الاسم
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),

              // السن
              Text(
                LocaleKeys.companion_yearsOld.tr(args: ['${patient.age}']),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
