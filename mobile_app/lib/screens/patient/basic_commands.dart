import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/data/commands_store.dart';
import 'package:mobile_app/data/device_session.dart';
import 'package:mobile_app/data/fake_data.dart';
import 'package:mobile_app/data/requests_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/models/command.dart';
import 'package:mobile_app/models/command_icons.dart';
import 'package:mobile_app/models/command_request.dart';
import 'package:mobile_app/models/command_type_ext.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/themes/assets_app.dart';
import 'package:mobile_app/themes/style_app.dart';
import 'package:mobile_app/services/focus_service.dart';
import 'package:mobile_app/utils/orientation_aware.dart';
import 'package:mobile_app/widgets/patient/command_card.dart';
import 'package:mobile_app/widgets/patient/confirm_command.dart';
import 'package:mobile_app/widgets/patient/emergency_countdown.dart';
import 'package:mobile_app/widgets/patient/patient_bottom_row.dart';
import 'package:mobile_app/widgets/patient/patient_header.dart';
import 'package:mobile_app/widgets/patient/sent_message.dart';

/// شاشة أوامر المريض (landscape).
/// الملف ده فيه المنطق بس (الصفحات، الإرسال، الطوارئ)،
/// والأشكال نفسها في lib/widgets/patient/
class BasicCommands extends StatefulWidget {
  const BasicCommands({super.key});

  @override
  State<BasicCommands> createState() => _BasicCommandsState();
}

class _BasicCommandsState extends State<BasicCommands> with OrientationAware {
  @override
  ScreenOrientation get orientation => ScreenOrientation.landscape;

  CommandType? _category; // null = بنعرض الفئات
  int _page = 0;
  String? _sentTitle; // لو فيه قيمة: بنعرض رسالة "تم الإرسال"
  Timer? _resetTimer;
  int? _emergencyCountdown; // لو فيه قيمة: بنعرض عدّاد إلغاء الطوارئ
  Timer? _countdownTimer;
  Command? _confirming; // لو فيه قيمة: بنعرض شاشة التأكيد (إرسال / إلغاء)
  bool _checkingFocus = false; // عشان ما يختارش أمرين ورا بعض

  @override
  void dispose() {
    _resetTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  // ---------- التنقل بين الصفحات ----------

  void _previous(int page, int pageCount) {
    if (_sentTitle != null) return;
    setState(() {
      if (page > 0) {
        _page = page - 1;
      } else if (_category != null) {
        _category = null; // من أول صفحة أوامر: رجوع للفئات
        _page = 0;
      } else {
        _page = pageCount - 1; // من أول صفحة فئات: لآخر صفحة
      }
    });
  }

  void _next(int page, int pageCount) {
    if (_sentTitle != null) return;
    setState(() => _page = (page + 1) % pageCount);
  }

  void _openCategory(CommandType category) {
    setState(() {
      _category = category;
      _page = 0;
    });
  }

  // ---------- إرسال أمر ----------

  /// المريض ثبّت على أمر: نسأل الـ EEG الأول
  /// - مركز → يتبعت على طول
  /// - مش مركز → شاشة التأكيد
  Future<void> _onCommandChosen(Command command) async {
    if (_checkingFocus || _sentTitle != null) return;
    _checkingFocus = true;
    final focused = await FocusService.isFocused();
    _checkingFocus = false;
    if (!mounted) return;

    if (focused) {
      _send(command);
    } else {
      setState(() => _confirming = command);
    }
  }

  void _confirmSend() {
    final command = _confirming;
    if (command == null) return;
    setState(() => _confirming = null);
    _send(command);
  }

  /// إلغاء: نرجع لنفس الصفحة ومفيش حاجة بتتبعت
  void _cancelConfirm() => setState(() => _confirming = null);

  void _send(Command command) {
    final title = command.titleFor(context.locale.languageCode);
    RequestsStore.instance.addRequest(
      patientId: DeviceSession.patientId,
      type: command.category,
      title: title,
      iconKey: command.iconKey,
    );
    CommandsStore.instance.recordUsage(command.id); // للإحصائيات (C3)
    _showSent(title);
  }

  // رسالة "تم الإرسال" ثانيتين تقريباً، وبعدها نرجع للفئات
  void _showSent(String title) {
    setState(() => _sentTitle = title);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        _sentTitle = null;
        _category = null;
        _page = 0;
      });
    });
  }

  // ---------- الطوارئ ----------

  // بعد التثبيت بنبدأ عدّاد، والمريض ممكن يلغي قبل ما يخلص
  void _startEmergencyCountdown() {
    if (_emergencyCountdown != null) return; // العدّاد شغال بالفعل
    _resetTimer?.cancel(); // لو كانت شاشة "تم الإرسال" ظاهرة
    _countdownTimer?.cancel();
    setState(() {
      _confirming = null; // الطوارئ أهم من أي تأكيد
      _sentTitle = null;
      _emergencyCountdown =
          CommandsStore.instance.settings.effectiveCancelSeconds;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = (_emergencyCountdown ?? 1) - 1;
      if (left <= 0) {
        timer.cancel();
        _confirmEmergency();
      } else {
        setState(() => _emergencyCountdown = left);
      }
    });
  }

  void _cancelEmergency() {
    _countdownTimer?.cancel();
    setState(() => _emergencyCountdown = null); // رجوع لنفس الشاشة
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(LocaleKeys.patientScreen_emergencyCancelled.tr()),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmEmergency() {
    final title = LocaleKeys.basicCommandsScreen_emergencyCommand.tr();
    RequestsStore.instance.addRequest(
      patientId: DeviceSession.patientId,
      type: CommandType.emergency,
      title: title,
      iconKey: 'emergency',
    );
    setState(() => _emergencyCountdown = null);
    _showSent(title);
  }

  // ---------- قائمة المرافق ----------

  Future<void> _logout() async {
    await DeviceSession.clear();
    if (!mounted) return;
    context.goNamed(AppRoutes.chooseScreen);
  }

  void _openProfile() {
    // مريض الجهاز ده (مؤقتاً من FakeData لحد الباك إند)
    final patient = FakeData.patients
        .where((p) => p.id == DeviceSession.patientId)
        .firstOrNull;
    if (patient == null) return;

    context.pushNamed(AppRoutes.profilePatient, extra: patient);
  }

  void _openSettings() => context.pushNamed(AppRoutes.settingsPatient);

  void _openManageCommands() =>
      context.pushNamed(AppRoutes.manageCommands);

  // ---------- أجزاء الشاشة ----------

  String _categoryImage(CommandType type) => switch (type) {
        CommandType.needs => AssetsApp.needs,
        CommandType.care => AssetsApp.care,
        CommandType.comfort => AssetsApp.comfort,
        CommandType.talk => AssetsApp.talk,
        CommandType.emergency => AssetsApp.needs, // مش بيتعرض كفئة
      };

  /// كارت واحد: فئة (لو لسه ما اخترناش فئة) أو أمر
  Widget _buildSlot(
    int index,
    List<Command> commands,
    double iconSize,
    Duration dwell,
  ) {
    if (_category == null) {
      final category = CommandsStore.categories[index];
      return CommandCard(
        image: AssetImage(_categoryImage(category)),
        title: category.label,
        iconSize: iconSize,
        dwell: dwell,
        onActivated: () => _openCategory(category),
      );
    }

    final command = commands[index];
    return CommandCard(
      image: commandImage(command.iconKey),
      title: command.titleFor(context.locale.languageCode),
      iconSize: iconSize,
      dwell: dwell,
      onActivated: () => _onCommandChosen(command),
    );
  }

  /// الجزء اللي في النص: رسالة الإرسال، أو "مفيش أوامر"، أو كارتين
  Widget _buildBody({
    required List<Command> commands,
    required int itemCount,
    required int start,
    required double iconSize,
    required Duration dwell,
  }) {
    if (_sentTitle != null) return SentMessage(title: _sentTitle!);

    if (itemCount == 0) {
      return Center(
        child: Text(
          LocaleKeys.patientScreen_noCommands.tr(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      );
    }

    return Row(
      children: [
        Expanded(child: _buildSlot(start, commands, iconSize, dwell)),
        const SizedBox(width: 12),
        Expanded(
          child: start + 1 < itemCount
              ? _buildSlot(start + 1, commands, iconSize, dwell)
              : const SizedBox(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    // شاشة التأكيد بتاخد الشاشة كلها (من غير padding)
    final confirming = _confirming;
    if (confirming != null) {
      return Scaffold(
        body: ConfirmCommand(
          title: confirming.titleFor(context.locale.languageCode),
          iconKey: confirming.iconKey,
          dwell: CommandsStore.instance.settings.dwell,
          onSend: _confirmSend,
          onCancel: _cancelConfirm,
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: StyleApp.pagePadding,
          child: ListenableBuilder(
            listenable: CommandsStore.instance,
            builder: (context, _) {
              final store = CommandsStore.instance;
              final settings = store.settings;

              // الطوارئ شغالة: بنعرض العدّاد بس
              if (_emergencyCountdown != null) {
                return EmergencyCountdown(
                  secondsLeft: _emergencyCountdown!,
                  dwell: settings.dwell,
                  onCancel: _cancelEmergency,
                );
              }

              // حساب الصفحات (كارتين في كل صفحة)
              final commands =
                  _category == null ? <Command>[] : store.enabledIn(_category!);
              final itemCount = _category == null
                  ? CommandsStore.categories.length
                  : commands.length;
              final pageCount = itemCount == 0 ? 1 : (itemCount + 1) ~/ 2;
              final page = _page >= pageCount ? pageCount - 1 : _page;

              return Column(
                children: [
                  PatientHeader(
                    title: _category == null
                        ? LocaleKeys.basicCommandsScreen_titleOfPage.tr()
                        : _category!.label,
                    page: page,
                    pageCount: pageCount,
                    onLogoLongPress: _logout,
                    onProfile: _openProfile,
                    onSettings: _openSettings,
                    onManageCommands: _openManageCommands,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _buildBody(
                      commands: commands,
                      itemCount: itemCount,
                      start: page * 2,
                      iconSize: size.height * 0.18,
                      dwell: settings.dwell,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PatientBottomRow(
                    height: size.height * 0.14,
                    dwell: settings.dwell,
                    emergencyDwell: settings.emergencyDwell,
                    showPrevious: _category != null || pageCount > 1,
                    showNext: pageCount > 1,
                    previousLabel: (_category != null && page == 0)
                        ? LocaleKeys.patientScreen_back.tr()
                        : LocaleKeys.patientScreen_previous.tr(),
                    onPrevious: () => _previous(page, pageCount),
                    onNext: () => _next(page, pageCount),
                    onEmergency: _startEmergencyCountdown,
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