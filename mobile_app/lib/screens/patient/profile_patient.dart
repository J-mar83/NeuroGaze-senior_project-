import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/themes/style_app.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

class ProfilePatient extends StatefulWidget {
  final Patient patient;

  const ProfilePatient({
    super.key,
    required this.patient,
  });

  @override
  State<ProfilePatient> createState() => _ProfilePatientState();
}

class _ProfilePatientState extends State<ProfilePatient> with OrientationAware {
  @override
  ScreenOrientation get orientation => ScreenOrientation.portrait;
  Patient get patient => widget.patient;

  // تغيير صورة المريض
  Future<void> _changeImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null || !mounted) return;

    setState(() {
      patient.imagePath = image.path;
    });
  }

  // تعديل بيانات المريض
  Future<void> _editProfile() async {
    final nameController =
        TextEditingController(text: patient.name);

    final ageController =
        TextEditingController(text: patient.age.toString());

    final notesController =
        TextEditingController(text: patient.notes);

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(LocaleKeys.ProfilePatient_title.tr(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: 450,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Patient Name
                    TextFormField(
                      controller: nameController,
                      decoration:InputDecoration(
                        labelText: LocaleKeys.ProfilePatient_fullName.tr(),
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return LocaleKeys.ProfilePatient_validateName.tr();
                        }
                        return null;
                      },
                    ),

                    const HeightSpacing(height: 18),

                    // Patient Age
                    TextFormField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: LocaleKeys.ProfilePatient_age.tr(),
                        prefixIcon: Icon(Icons.cake_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final age = int.tryParse(value ?? '');

                        if (age == null || age < 0) {
                          return LocaleKeys.ProfilePatient_validateAge.tr();
                        }

                        return null;
                      },
                    ),

                    const HeightSpacing(height: 18),

                    // Patient Notes
                    TextFormField(
                      controller: notesController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.ProfilePatient_notes.tr(),
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child:Text(LocaleKeys.ProfilePatient_cancel.tr()),
            ),

            ElevatedButton.icon(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              icon: const Icon(Icons.save_outlined),
              label:Text(LocaleKeys.ProfilePatient_saveChange.tr()),
            ),
          ],
        );
      },
    );

    // حفظ التعديلات في بيانات المريض الحالية
    if (result == true && mounted) {
      setState(() {
        patient.name = nameController.text.trim();

        patient.age = int.parse(ageController.text);

        patient.notes = notesController.text.trim();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.ProfilePatient_updateProfile.tr()),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    nameController.dispose();
    ageController.dispose();
    notesController.dispose();
  }

  // Patient Avatar
  Widget _patientAvatar(ThemeData theme) {
    final hasImage = patient.imagePath != null &&
        File(patient.imagePath!).existsSync();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: theme.colorScheme.primaryContainer,
          backgroundImage: hasImage
              ? FileImage(File(patient.imagePath!))
              : null,
          child: !hasImage
              ? Icon(
                  Icons.person,
                  size: 52,
                  color: theme.colorScheme.primary,
                )
              : null,
        ),

        Positioned(
          bottom: 0,
          right: 0,
          child: Material(
            color: theme.colorScheme.primary,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: _changeImage,
              icon: const Icon(
                Icons.camera_alt_outlined,
                color: Colors.white,
                size: 20,
              ),
              tooltip: LocaleKeys.ProfilePatient_changePhoto.tr(),
              constraints: const BoxConstraints(
                minWidth: 38,
                minHeight: 38,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }

  // Information Card
  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    required ThemeData theme,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 30,
              color: theme.colorScheme.primary,
            ),

            const WidthSpacing(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge,
                  ),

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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: StyleApp.pagePadding,
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Text(LocaleKeys.ProfilePatient_title.tr(),
                    style: theme.textTheme.headlineSmall,
                  ),

                  const Spacer(),

                  // Edit Profile Button
                  ElevatedButton.icon(
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label:Text(LocaleKeys.ProfilePatient_edit.tr()),
                  ),
                ],
              ),

              const HeightSpacing(height: 20),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Patient Information
                    Expanded(
                      flex: 3,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _patientAvatar(theme),

                            const HeightSpacing(height: 14),

                            Text(
                              patient.name,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),

                            const HeightSpacing(height: 6),

                            Text(LocaleKeys.ProfilePatient_patient.tr(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const WidthSpacing(width: 18),

                    // Patient Details
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          // Name and Age
                          Expanded(
                            child: Row(
                              children: [
                                _infoCard(
                                  icon: Icons.person_outline,
                                  title: LocaleKeys.ProfilePatient_fullName.tr(),
                                  value: patient.name,
                                  theme: theme,
                                ),

                                const WidthSpacing(width: 12),

                                _infoCard(
                                  icon: Icons.cake_outlined,
                                  title: LocaleKeys.ProfilePatient_age.tr(),
                                  value: patient.age.toString(),
                                  theme: theme,
                                ),
                              ],
                            ),
                          ),

                          const HeightSpacing(height: 12),

                          // Notes
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.notes,
                                        color: theme.colorScheme.primary,
                                      ),

                                      const WidthSpacing(width: 10),

                                      Text(LocaleKeys.ProfilePatient_notes.tr(),
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: Text(
                                        patient.notes.isEmpty
                                            ? LocaleKeys.ProfilePatient_validatenotes.tr()
                                            : patient.notes,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const HeightSpacing(height: 12),

                          // Caregiver Link Code
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.link,
                                    color: theme.colorScheme.primary,
                                    size: 30,
                                  ),

                                  const WidthSpacing(width: 12),

                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(LocaleKeys.ProfilePatient_linkCode.tr(),
                                          style: theme.textTheme.bodySmall,
                                        ),

                                        const HeightSpacing(height: 5),

                                        Text(
                                          patient.linkCode,
                                          style: theme.textTheme.titleMedium ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  IconButton(
                                    tooltip:LocaleKeys.ProfilePatient_copyCode.tr(),
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(
                                          text: patient.linkCode,
                                        ),
                                      );

                                      ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(LocaleKeys.ProfilePatient_copiedCode.tr()),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.copy),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
