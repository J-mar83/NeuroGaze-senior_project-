import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/themes/style_app.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/patient/edit_profile.dart';
import 'package:mobile_app/widgets/patient/patient_avatar.dart';
import 'package:mobile_app/widgets/patient/patient_card.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';
class ProfilePatient extends StatefulWidget {
  final Patient patient;

  const ProfilePatient({super.key, required this.patient});

  @override
  State<ProfilePatient> createState() => _ProfilePatientState();
}

class _ProfilePatientState extends State<ProfilePatient>
    with OrientationAware {
  @override
  ScreenOrientation get orientation => ScreenOrientation.portrait;

  Patient get patient => widget.patient;

  // ---------- أفعال ----------

  /// تغيير صورة المريض من المعرض
  Future<void> _changeImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (image == null || !mounted) return;
    setState(() => patient.imagePath = image.path);
  }

  /// تعديل الاسم / السن / الملاحظات
  Future<void> _editProfile() async {
    final result = await showDialog<EditProfileResult>(
      context: context,
      builder: (_) => EditProfileDialog(patient: patient),
    );
    if (result == null || !mounted) return; // اتلغى

    setState(() {
      patient.name = result.name;
      patient.age = result.age;
      patient.notes = result.notes;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(LocaleKeys.ProfilePatient_updateProfile.tr()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------- أجزاء الشاشة ----------

  /// أقل من العرض ده = موبايل بالطول (عمود واحد)
  static const double _wideBreakpoint = 600;

  Widget _buildHeader(ThemeData theme, {required bool isWide}) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        const SizedBox(width: 12),
        // Expanded + ellipsis عشان العنوان الطويل ما يعملش overflow
        Expanded(
          child: Text(
            LocaleKeys.ProfilePatient_title.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(width: 8),
        // على الموبايل: أيقونة بس، وعلى الشاشة العريضة: أيقونة + نص
        if (isWide)
          ElevatedButton.icon(
            onPressed: _editProfile,
            icon: const Icon(Icons.edit_outlined),
            label: Text(LocaleKeys.ProfilePatient_labeledit.tr()),
          )
        else
          IconButton(
            tooltip: LocaleKeys.ProfilePatient_labeledit.tr(),
            onPressed: _editProfile,
            icon: const Icon(Icons.edit_outlined),
          ),
      ],
    );
  }

  /// الصورة + الاسم
  Widget _buildIdentity(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: profileBoxDecoration(theme, radius: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PatientAvatar(
            imagePath: patient.imagePath,
            onChangePhoto: _changeImage,
          ),
          const HeightSpacing(height: 14),
          Text(
            patient.name.isEmpty ? '--' : patient.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const HeightSpacing(height: 6),
          Text(
            LocaleKeys.ProfilePatient_patient.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  /// الاسم والسن، الملاحظات، كود الربط
  /// كل كارت بياخد الارتفاع اللي محتاجه (من غير Expanded)
  Widget _buildDetails() {
    final nameCard = InfoCard(
      icon: Icons.person_outline,
      title: LocaleKeys.ProfilePatient_fullName.tr(),
      value: patient.name,
    );
    final ageCard = InfoCard(
      icon: Icons.cake_outlined,
      title: LocaleKeys.ProfilePatient_age.tr(),
      value: patient.age.toString(),
    );

    return Column(
      children: [
        // لو المساحة ضيقة الكارتين ينزلوا تحت بعض
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 420) {
              return Column(
                children: [
                  nameCard,
                  const HeightSpacing(height: 12),
                  ageCard,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: nameCard),
                const WidthSpacing(width: 12),
                Expanded(child: ageCard),
              ],
            );
          },
        ),
        const HeightSpacing(height: 12),
        NotesCard(notes: patient.notes),
        const HeightSpacing(height: 12),
        LinkCodeCard(code: patient.linkCode),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: StyleApp.pagePadding,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= _wideBreakpoint;

              return Column(
                children: [
                  _buildHeader(theme, isWide: isWide),
                  const HeightSpacing(height: 16),
                  // الهيدر ثابت والمحتوى بيعمل scroll
                  Expanded(
                    child: SingleChildScrollView(
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: _buildIdentity(theme)),
                                const WidthSpacing(width: 18),
                                Expanded(flex: 5, child: _buildDetails()),
                              ],
                            )
                          : Column(
                              children: [
                                _buildIdentity(theme),
                                const HeightSpacing(height: 12),
                                _buildDetails(),
                              ],
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
