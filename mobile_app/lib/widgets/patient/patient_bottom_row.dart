import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/widgets/gaze_button.dart';

/// الصف الثابت تحت في شاشة المريض: السابق | الطوارئ | التالي
class PatientBottomRow extends StatelessWidget {
  final double height;
  final Duration dwell;
  final Duration emergencyDwell;
  final bool showPrevious;
  final bool showNext;
  final String previousLabel; // "السابق" أو "رجوع"
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onEmergency;

  const PatientBottomRow({
    super.key,
    required this.height,
    required this.dwell,
    required this.emergencyDwell,
    required this.showPrevious,
    required this.showNext,
    required this.previousLabel,
    required this.onPrevious,
    required this.onNext,
    required this.onEmergency,
  });

  static const _emergencyColor = Color(0xFFB75151);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // الصف ده دايماً LTR: السابق على شمال الشاشة والتالي على اليمين،
    // حتى لو اللغة عربي (من غير كده Flutter بيقلب الترتيب)
    return SizedBox(
      height: height,
      child: Directionality(
        textDirection: ui.TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: showPrevious
                  ? _NavButton(
                      icon: Icons.arrow_back_ios_new,
                      label: previousLabel,
                      dwell: dwell,
                      onActivated: onPrevious,
                    )
                  : const SizedBox(),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: GazeButton(
                color: _emergencyColor,
                progressColor: Colors.white,
                dwell: emergencyDwell, // أطول عشان ما يتفعّلش بالغلط
                onActivated: onEmergency,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.warning_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      LocaleKeys.basicCommandsScreen_emergencyCommand.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: showNext
                  ? _NavButton(
                      icon: Icons.arrow_forward_ios,
                      label: LocaleKeys.patientScreen_next.tr(),
                      dwell: dwell,
                      onActivated: onNext,
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }
}

/// زرار السابق / التالي
class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Duration dwell;
  final VoidCallback onActivated;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.dwell,
    required this.onActivated,
  });

  @override
  Widget build(BuildContext context) {
    return GazeButton(
      dwell: dwell,
      onActivated: onActivated,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
