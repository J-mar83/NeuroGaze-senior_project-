import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/patient.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

/// البيانات الجديدة اللي الـ dialog بيرجعها لما المرافق يدوس حفظ
class EditProfileResult {
  final String name;
  final int age;
  final String notes;

  const EditProfileResult({
    required this.name,
    required this.age,
    required this.notes,
  });
}

class EditProfileDialog extends StatefulWidget {
  final Patient patient;

  const EditProfileDialog({super.key, required this.patient});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.patient.name);
    _age = TextEditingController(text: widget.patient.age.toString());
    _notes = TextEditingController(text: widget.patient.notes);
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      EditProfileResult(
        name: _name.text.trim(),
        age: int.parse(_age.text),
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        LocaleKeys.ProfilePatient_title.tr(),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الاسم
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.ProfilePatient_fullName.tr(),
                    prefixIcon: const Icon(Icons.person_outline),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? LocaleKeys.ProfilePatient_validateName.tr()
                      : null,
                ),
                const HeightSpacing(height: 18),

                // السن
                TextFormField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: LocaleKeys.ProfilePatient_age.tr(),
                    prefixIcon: const Icon(Icons.cake_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final age = int.tryParse(value ?? '');
                    return (age == null || age < 0)
                        ? LocaleKeys.ProfilePatient_validateAge.tr()
                        : null;
                  },
                ),
                const HeightSpacing(height: 18),

                // الملاحظات
                TextFormField(
                  controller: _notes,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.ProfilePatient_notes.tr(),
                    alignLabelWithHint: true,
                    prefixIcon: const Icon(Icons.notes),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // null = اتلغى
          child: Text(LocaleKeys.ProfilePatient_cancel.tr()),
        ),
        ElevatedButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: Text(LocaleKeys.ProfilePatient_saveChange.tr()),
        ),
      ],
    );
  }
}
