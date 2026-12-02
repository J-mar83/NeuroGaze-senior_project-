import 'package:flutter/material.dart';
import 'package:mobile_app/widgets/gaze_button.dart';

/// كارت كبير في شاشة المريض (فئة أو أمر): صورة + عنوان، بيتفعّل بالنظر.
class CommandCard extends StatelessWidget {
  final ImageProvider image; // AssetImage أو FileImage
  final String title;
  final double iconSize;
  final Duration dwell;
  final VoidCallback onActivated;

  const CommandCard({
    super.key,
    required this.image,
    required this.title,
    required this.iconSize,
    required this.dwell,
    required this.onActivated,
  });

  @override
  Widget build(BuildContext context) {
    return GazeButton(
      dwell: dwell,
      onActivated: onActivated,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Image(
              image: image,
              height: iconSize,
              width: iconSize,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}
