import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/widgets/gaze_button.dart';

/// شاشة عدّاد الطوارئ: الرقم بينزل، والمريض يقدر يلغي بالنظر قبل ما يخلص
class EmergencyCountdown extends StatelessWidget {
  final int secondsLeft;
  final Duration dwell; // مدة التثبيت على زرار الإلغاء
  final VoidCallback onCancel;

  const EmergencyCountdown({
    super.key,
    required this.secondsLeft,
    required this.dwell,
    required this.onCancel,
  });

  static const _emergencyColor = Color(0xFFB75151);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_rounded, color: _emergencyColor, size: 56),
          const SizedBox(height: 8),
          Text(
            LocaleKeys.patientScreen_emergencyCountdown.tr(),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(
            '$secondsLeft',
            style: theme.textTheme.displayLarge?.copyWith(
              color: _emergencyColor,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: size.width * 0.5,
            height: size.height * 0.25,
            child: GazeButton(
              dwell: dwell,
              onActivated: onCancel,
              child: Center(
                child: Text(
                  LocaleKeys.patientScreen_cancel.tr(),
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
