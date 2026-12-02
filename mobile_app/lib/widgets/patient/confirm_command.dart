import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command_icons.dart';
import 'package:mobile_app/themes/colors_app.dart';

/// شاشة التأكيد (landscape): بتظهر لو الـ EEG قال إن المريض مش مركز.
class ConfirmCommand extends StatelessWidget {
  final String title; // اسم الأمر (مثلاً "ماء")
  final String iconKey; // أيقونة الأمر اللي في النص
  final Duration dwell;
  final VoidCallback onSend;
  final VoidCallback onCancel;

  const ConfirmCommand({
    super.key,
    required this.title,
    required this.iconKey,
    required this.dwell,
    required this.onSend,
    required this.onCancel,
  });

  // ألوان زي التصميم
  static const _sendColor = AppColors.primaryColor;
  static const _cancelDark = Color(0xFF161E4A); // كحلي
  static const _cancelLight = Color(0xFFE8D7B9); // بيج

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cancelColor = isDark ? _cancelDark : _cancelLight;
    final cancelText = isDark ? Colors.white : const Color(0xFF2B1D0E);
    final size = MediaQuery.sizeOf(context);
    final circle = size.height * 0.30; // الدايرة اللي في النص

    final seconds = (dwell.inMilliseconds / 1000).toStringAsFixed(
      dwell.inMilliseconds % 1000 == 0 ? 0 : 1,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        Row(
          children: [
            // ---------- إرسال ----------
            Expanded(
              child: _GazeChoice(
                color: _sendColor,
                textColor: Colors.white,
                dwell: dwell,
                alwaysShowBar: true,
                onActivated: onSend,
                question: LocaleKeys.confirmCommand_question.tr(args: [title]),
                icon: Icons.check_rounded,
                label: LocaleKeys.confirmCommand_send.tr(),
                hint: LocaleKeys.confirmCommand_lookFor.tr(args: [seconds]),
                // مسافة عشان الكلام ما يتغطاش بالدايرة
                sidePadding: circle / 2,
                circleOnEnd: true,
              ),
            ),

            // ---------- إلغاء ----------
            Expanded(
              child: _GazeChoice(
                color: cancelColor,
                textColor: cancelText,
                dwell: dwell,
                alwaysShowBar: false,
                onActivated: onCancel,
                icon: Icons.close_rounded,
                label: LocaleKeys.confirmCommand_cancel.tr(),
                hint: LocaleKeys.confirmCommand_nothingSent.tr(),
                sidePadding: circle / 2,
                circleOnEnd: false,
              ),
            ),
          ],
        ),

        // ---------- أيقونة الأمر في النص ----------
        IgnorePointer(
          child: Container(
            width: circle,
            height: circle,
            padding: EdgeInsets.all(circle * 0.22),
            decoration: BoxDecoration(
              color: cancelColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark
                    ? const Color(0xFF2A3570)
                    : const Color(0xFFC9B48F),
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 16),
              ],
            ),
            child: ClipOval(
              child: Image(image: commandImage(iconKey), fit: BoxFit.cover),
            ),
          ),
        ),
      ],
    );
  }
}

/// نص الشاشة (إرسال أو إلغاء): بيتفعّل بالتثبيت، وفيه شريط تقدم.
/// دلوقتي بنحاكي النظر بالضغط المستمر (زي GazeButton).
class _GazeChoice extends StatefulWidget {
  final Color color;
  final Color textColor;
  final Duration dwell;
  final bool alwaysShowBar; // إرسال: الشريط ظاهر دايماً، إلغاء: وقت التثبيت بس
  final VoidCallback onActivated;
  final String? question;
  final IconData icon;
  final String label;
  final String hint;
  final double sidePadding;
  final bool circleOnEnd; // الدايرة على أنهي ناحية من النص ده

  const _GazeChoice({
    required this.color,
    required this.textColor,
    required this.dwell,
    required this.alwaysShowBar,
    required this.onActivated,
    this.question,
    required this.icon,
    required this.label,
    required this.hint,
    required this.sidePadding,
    required this.circleOnEnd,
  });

  @override
  State<_GazeChoice> createState() => _GazeChoiceState();
}

class _GazeChoiceState extends State<_GazeChoice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.dwell)
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _controller.reset();
            widget.onActivated();
          }
        });

  @override
  void didUpdateWidget(_GazeChoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dwell != widget.dwell) _controller.duration = widget.dwell;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.textColor;
    final size = MediaQuery.sizeOf(context);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _controller.forward(),
      onPointerUp: (_) => _controller.reset(),
      onPointerCancel: (_) => _controller.reset(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = _controller.value;

          return Container(
            // بيفتح شوية وهو بيتملي عشان المريض يحس إنه شغال
            color: Color.lerp(widget.color, Colors.white, progress * 0.12),
            padding: EdgeInsetsDirectional.only(
              start: widget.circleOnEnd ? 24 : widget.sidePadding + 16,
              end: widget.circleOnEnd ? widget.sidePadding + 16 : 24,
              top: 16,
              bottom: 16,
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.question != null) ...[
                    Text(
                      widget.question!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(color: c),
                    ),
                    SizedBox(height: size.height * 0.04),
                  ],
                  Icon(widget.icon, color: c, size: size.height * 0.14),
                  const SizedBox(height: 8),
                  Text(
                    widget.label,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: c,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.hint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // شريط التقدم
                  SizedBox(
                    width: size.width * 0.22,
                    height: 6,
                    child: Opacity(
                      opacity: widget.alwaysShowBar || progress > 0 ? 1 : 0,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: progress,
                          color: c,
                          backgroundColor: c.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
