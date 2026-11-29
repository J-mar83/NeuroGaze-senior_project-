import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_app/data/commands_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/command_type_ext.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/commands/add_command_dialog.dart';
import 'package:mobile_app/widgets/commands/command_manage_tile.dart';
import 'package:mobile_app/widgets/commands/suggested_order_card.dart';

/// إدارة الأوامر (C2) + الإحصائيات والترتيب المقترح (C3).
/// على جهاز المريض، والمرافق بيفتحها من قائمة ☰ (tap عادي، portrait).
class ManageCommandsScreen extends StatefulWidget {
  const ManageCommandsScreen({super.key});

  @override
  State<ManageCommandsScreen> createState() => _ManageCommandsScreenState();
}

class _ManageCommandsScreenState extends State<ManageCommandsScreen>
    with OrientationAware, SingleTickerProviderStateMixin {
  @override
  ScreenOrientation get orientation => ScreenOrientation.portrait;

  final _store = CommandsStore.instance;
  late final TabController _tabs = TabController(
    length: CommandsStore.categories.length,
    vsync: this,
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  CommandType get _currentCategory => CommandsStore.categories[_tabs.index];

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------- أفعال ----------

  Future<void> _addCommand() async {
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => AddCommandDialog(initialCategory: _currentCategory),
    );
    if (added == true && mounted) {
      _snack(LocaleKeys.manageCommands_added.tr());
    }
  }

  Future<void> _deleteCommand(Command command) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(LocaleKeys.manageCommands_deleteTitle.tr()),
        content: Text(
          LocaleKeys.manageCommands_deleteBody.tr(
            args: [command.titleFor(context.locale.languageCode)],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(LocaleKeys.manageCommands_cancel.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(LocaleKeys.manageCommands_delete.tr()),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _store.deleteCustom(command.id);
      if (mounted) _snack(LocaleKeys.manageCommands_deleted.tr());
    }
  }

  Future<void> _applySuggested(CommandType category) async {
    await _store.applySuggestedOrder(category);
    if (mounted) _snack(LocaleKeys.manageCommands_applied.tr());
  }

  Future<void> _resetUsage(CommandType category) async {
    await _store.resetUsage(category);
    if (mounted) _snack(LocaleKeys.manageCommands_resetDone.tr());
  }

  // ---------- تاب فئة واحدة ----------

  Widget _buildCategoryTab(CommandType category) {
    final commands = _store.allIn(category);
    final visibleCount = commands.where((c) => c.enabled).length;

    return ListView(
      // مسافة تحت عشان زرار الإضافة ما يغطيش آخر سطر
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        // C3: الترتيب المقترح (بيظهر بس لو مختلف عن الحالي)
        if (_store.hasSuggestion(category))
          SuggestedOrderCard(
            suggested: _store.suggestedOrder(category),
            onApply: () => _applySuggested(category),
          ),

        // تحذير لو كل الأوامر مخفية
        if (commands.isNotEmpty && visibleCount == 0)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(LocaleKeys.manageCommands_allHidden.tr()),
            ),
          ),

        // الأوامر
        for (final command in commands)
          CommandManageTile(
            command: command,
            usage: _store.usageOf(command.id),
            onEnabledChanged: (value) => _store.setEnabled(command.id, value),
            onDelete:
                command.isCustom ? () => _deleteCommand(command) : null,
          ),

        // تصفير الإحصائيات
        if (_store.totalUsageIn(category) > 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _resetUsage(category),
              icon: const Icon(Icons.restart_alt),
              label: Text(LocaleKeys.manageCommands_resetUsage.tr()),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.manageCommands_title.tr()),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: [
            for (final c in CommandsStore.categories)
              Tab(icon: Icon(c.icon), text: c.label),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCommand,
        icon: const Icon(Icons.add),
        label: Text(LocaleKeys.manageCommands_add.tr()),
      ),
      body: ListenableBuilder(
        listenable: _store, // أي إضافة / إخفاء / ترتيب → الشاشة تتحدث
        builder: (context, _) => TabBarView(
          controller: _tabs,
          children: [
            for (final c in CommandsStore.categories) _buildCategoryTab(c),
          ],
        ),
      ),
    );
  }
}
