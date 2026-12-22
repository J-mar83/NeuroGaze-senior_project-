import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';

/// صورة المريض (أو أيقونة لو مفيش صورة) + زرار كاميرا لتغييرها
class PatientAvatar extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onChangePhoto;

  const PatientAvatar({
    super.key,
    required this.imagePath,
    required this.onChangePhoto,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imagePath != null && File(imagePath!).existsSync();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: theme.colorScheme.primaryContainer,
          backgroundImage: hasImage ? FileImage(File(imagePath!)) : null,
          child: hasImage
              ? null
              : Icon(
                  Icons.person,
                  size: 52,
                  color: theme.colorScheme.primary,
                ),
        ),
        // Directional عشان الزرار يتعكس صح في العربي (RTL)
        PositionedDirectional(
          bottom: 0,
          end: 0,
          child: Material(
            color: theme.colorScheme.primary,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: onChangePhoto,
              icon: const Icon(
                Icons.camera_alt_outlined,
                color: Colors.white,
                size: 20,
              ),
              tooltip: LocaleKeys.ProfilePatient_changePhoto.tr(),
              constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
