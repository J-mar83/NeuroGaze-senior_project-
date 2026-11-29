import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/data/fake_data.dart';
import 'package:mobile_app/data/requests_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/themes/colors_app.dart';
import 'package:mobile_app/widgets/patient/patient_card.dart';
import 'package:mobile_app/widgets/request_tile.dart';
/// صفحة تفاصيل المريض (تطبيق المرافق):
/// الصورة + الاسم + السن + ملخص الطلبات + الملاحظات + سجل النشاط
class PatientDetailsScreen extends StatelessWidget {
  final String patientId;

  const PatientDetailsScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    final patient = FakeData.patients.firstWhere((p) => p.id == patientId);

    return Scaffold(
      appBar: AppBar(title: Text(patient.name)),
      body: ListenableBuilder(
        listenable: RequestsStore.instance,
        builder: (context, _) {
          final requests = RequestsStore.instance.forPatient(patientId);
          final pending = requests.where((r) => r.executedAt == null).length;
          final done = requests.length - pending;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Header(patient: patient),
              const SizedBox(height: 16),

              // ملخص الطلبات
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      icon: Icons.hourglass_top,
                      color: AppColors.emergency,
                      value: '$pending',
                      label: LocaleKeys.companion_pending.tr(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      value: '$done',
                      label: LocaleKeys.companion_done.tr(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // الملاحظات
              _NotesSection(notes: patient.notes),
              const SizedBox(height: 24),

              // سجل النشاط
              Text(
                LocaleKeys.companion_activityLog.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (requests.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(LocaleKeys.companion_noActivityYet.tr()),
                  ),
                )
              else
                ...requests.map(
                  (r) => RequestTile(
                    request: r,
                    onTap: () => context.pushNamed(
                      AppRoutes.requestDetails,
                      pathParameters: {'id': r.id},
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// الصورة (أو أول حرف) + الاسم + السن
class _Header extends StatelessWidget {
  final Patient patient;

  const _Header({required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imagePath = patient.imagePath;
    final hasImage = imagePath != null && File(imagePath).existsSync();
    final name = patient.name;

    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: theme.colorScheme.primaryContainer,
          backgroundImage: hasImage ? FileImage(File(imagePath)) : null,
          child: hasImage
              ? null
              : Text(
                  name.isNotEmpty ? name[0] : '?',
                  style: theme.textTheme.headlineMedium,
                ),
        ),
        const SizedBox(height: 12),
        Text(name, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          LocaleKeys.companion_yearsOld.tr(args: ['${patient.age}']),
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

/// مربع رقم صغير (مستني / اتنفذ)
class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: profileBoxDecoration(theme),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.titleLarge),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// الملاحظات كاملة (من غير ما تتقص)
class _NotesSection extends StatelessWidget {
  final String notes;

  const _NotesSection({required this.notes});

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
              const SizedBox(width: 10),
              Text(
                LocaleKeys.companion_notes.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notes.isEmpty ? '--' : notes,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
