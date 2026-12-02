import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/data/commands_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command_icons.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/command_type_ext.dart';
import 'package:mobile_app/services/command_photo_service.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

/// Dialog إضافة أمر جديد: الفئة + الاسم بالعربي والإنجليزي + أيقونة.
/// بيرجّع true لو الأمر اتضاف.
class AddCommandDialog extends StatefulWidget {
  /// الفئة اللي تبقى مختارة أول ما الـ dialog يفتح (التاب الحالي)
  final CommandType initialCategory;

  const AddCommandDialog({super.key, required this.initialCategory});

  @override
  State<AddCommandDialog> createState() => _AddCommandDialogState();
}

class _AddCommandDialogState extends State<AddCommandDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleAr = TextEditingController();
  final _titleEn = TextEditingController();

  late CommandType _category = widget.initialCategory;
  String? _iconKey; // أيقونة جاهزة أو "file:..." لصورة من الجهاز
  String? _photoKey; // الصورة اللي اتختارت من الجهاز (لو فيه)
  bool _showIconError = false;
  bool _saving = false;
  bool _saved = false; // عشان لو اتلغى نمسح الصورة اللي اتنسخت

  @override
  void dispose() {
    // المرافق اختار صورة وبعدين لغى: نمسحها عشان ما تفضلش واخدة مساحة
    if (!_saved && _photoKey != null) {
      CommandPhotoService.delete(_photoKey!);
    }
    _titleAr.dispose();
    _titleEn.dispose();
    super.dispose();
  }

  /// يختار صورة من معرض الجهاز
  Future<void> _pickPhoto() async {
    final key = await CommandPhotoService.pickFromGallery();
    if (key == null || !mounted) return; // رجع من غير ما يختار

    // لو كان مختار صورة قبلها، نمسح القديمة
    if (_photoKey != null) await CommandPhotoService.delete(_photoKey!);

    setState(() {
      _photoKey = key;
      _iconKey = key;
      _showIconError = false;
    });
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _showIconError = _iconKey == null);
    if (!formOk || _iconKey == null) return;

    setState(() => _saving = true);
    await CommandsStore.instance.addCustom(
      category: _category,
      titleAr: _titleAr.text.trim(),
      titleEn: _titleEn.text.trim(),
      iconKey: _iconKey!,
    );
    _saved = true;
    if (mounted) Navigator.pop(context, true);
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? LocaleKeys.manageCommands_required.tr()
      : null;

  /// مربع واحد في شبكة الاختيار (أيقونة أو صورة)
  Widget _buildChoice({
    required ThemeData theme,
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _buildIconPicker(ThemeData theme) {
    final keys = commandIconKeys;
    // أول مربع: "من الجهاز"، وبعده الصورة المختارة (لو فيه)، وبعدين الأيقونات
    final extra = _photoKey == null ? 1 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LocaleKeys.manageCommands_chooseIcon.tr(),
          style: theme.textTheme.titleSmall,
        ),
        const HeightSpacing(height: 8),
        SizedBox(
          height: 180,
          child: GridView.builder(
            itemCount: keys.length + extra,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              // 1) زرار "من الجهاز"
              if (index == 0) {
                return _buildChoice(
                  theme: theme,
                  selected: false,
                  onTap: _pickPhoto,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        LocaleKeys.manageCommands_fromDevice.tr(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                );
              }

              // 2) الصورة اللي اتختارت من الجهاز
              if (_photoKey != null && index == 1) {
                return _buildChoice(
                  theme: theme,
                  selected: _iconKey == _photoKey,
                  onTap: () => setState(() => _iconKey = _photoKey),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image(
                      image: commandImage(_photoKey!),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }

              // 3) الأيقونات الجاهزة
              final key = keys[index - extra];
              return _buildChoice(
                theme: theme,
                selected: key == _iconKey,
                onTap: () => setState(() {
                  _iconKey = key;
                  _showIconError = false;
                }),
                child: Image(image: commandImage(key), fit: BoxFit.contain),
              );
            },
          ),
        ),
        if (_showIconError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              LocaleKeys.manageCommands_iconRequired.tr(),
              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(LocaleKeys.manageCommands_addTitle.tr()),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الفئة
                DropdownButtonFormField<CommandType>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.manageCommands_category.tr(),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final c in CommandsStore.categories)
                      DropdownMenuItem(
                        value: c,
                        child: Row(
                          children: [
                            Icon(c.icon, size: 20),
                            const WidthSpacing(width: 8),
                            Text(c.label),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _category = value ?? _category),
                ),
                const HeightSpacing(height: 14),

                // الاسم بالعربي
                TextFormField(
                  controller: _titleAr,
                  textDirection: ui.TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.manageCommands_titleAr.tr(),
                    hintText: 'مثال: عصير',
                    border: const OutlineInputBorder(),
                  ),
                  validator: _required,
                ),
                const HeightSpacing(height: 14),

                // الاسم بالإنجليزي
                TextFormField(
                  controller: _titleEn,
                  textDirection: ui.TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: LocaleKeys.manageCommands_titleEn.tr(),
                    hintText: 'e.g. Juice',
                    border: const OutlineInputBorder(),
                  ),
                  validator: _required,
                ),
                const HeightSpacing(height: 14),

                _buildIconPicker(theme),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(LocaleKeys.manageCommands_cancel.tr()),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.add),
          label: Text(LocaleKeys.manageCommands_add.tr()),
        ),
      ],
    );
  }
}
