import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/data/commands_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command_icons.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/command_type_ext.dart';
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
  String? _iconKey;
  bool _showIconError = false;
  bool _saving = false;

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    super.dispose();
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
    if (mounted) Navigator.pop(context, true);
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? LocaleKeys.manageCommands_required.tr()
      : null;

  Widget _buildIconPicker(ThemeData theme) {
    final keys = commandIconKeys;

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
            itemCount: keys.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final key = keys[index];
              final selected = key == _iconKey;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() {
                  _iconKey = key;
                  _showIconError = false;
                }),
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
                  child: Image.asset(commandIcon(key), fit: BoxFit.contain),
                ),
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
