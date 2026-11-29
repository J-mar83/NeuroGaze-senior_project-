import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_app/data/patients_store.dart';
import 'package:mobile_app/data/requests_store.dart';
import 'package:mobile_app/generated/locale_keys.g.dart';
import 'package:mobile_app/routers/app_routes.dart';
import 'package:mobile_app/screens/companion/scan_qr_screen.dart';
import 'package:mobile_app/widgets/patient/patient_card.dart';
import 'package:mobile_app/widgets/spacing_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _query = '';

  // ---------- ربط مريض ----------

  /// زرار + : بيفتح اختيارين (كتابة الكود / QR)
  void _showLinkOptions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.linkPatient_title.tr(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const HeightSpacing(height: 12),

              // 1) كتابة الكود
              ListTile(
                leading: const Icon(Icons.keyboard_outlined),
                title: Text(LocaleKeys.linkPatient_typeCode.tr()),
                subtitle: Text(LocaleKeys.linkPatient_typeCodeSub.tr()),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showCodeDialog();
                },
              ),

              // 2) مسح QR بالكاميرا
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: Text(LocaleKeys.linkPatient_scanQr.tr()),
                subtitle: Text(LocaleKeys.linkPatient_scanQrSub.tr()),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _scanQr();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dialog كتابة الكود
  Future<void> _showCodeDialog() async {
    final result = await showDialog<LinkResult>(
      context: context,
      builder: (_) => const _LinkCodeDialog(),
    );

    if (!mounted || result == null) return; // اتلغى
    _showLinkResult(result);
  }

  /// يفتح الكاميرا، ولما يقرا كود يحاول يربط بيه
  Future<void> _scanQr() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanQrScreen()),
    );
    if (!mounted || code == null) return; // رجع من غير ما يمسح

    _showLinkResult(PatientsStore.instance.linkByCode(code));
  }

  /// رسالة النتيجة (مشتركة بين الكود والـ QR)
  void _showLinkResult(LinkResult result) {
    final message = switch (result) {
      LinkResult.success => LocaleKeys.linkPatient_linked.tr(),
      LinkResult.alreadyLinked => LocaleKeys.linkPatient_alreadyLinked.tr(),
      LinkResult.notFound => LocaleKeys.linkPatient_notFound.tr(),
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ---------- الشاشة ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showLinkOptions,
        tooltip: LocaleKeys.linkPatient_title.tr(),
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.companion_navPatients.tr(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const HeightSpacing(height: 12),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: LocaleKeys.companion_searchPatients.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const HeightSpacing(height: 16),
            Expanded(
              // بيسمع للاتنين: الطلبات (عدد الـ pending) والمرضى (لما حد يتضاف)
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  RequestsStore.instance,
                  PatientsStore.instance,
                ]),
                builder: (context, _) {
                  final query = _query.trim().toLowerCase();
                  final filtered = PatientsStore.instance.linked
                      .where((p) => p.name.toLowerCase().contains(query))
                      .toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Text(LocaleKeys.companion_noPatients.tr()),
                    );
                  }

                  return GridView.builder(
                    itemCount: filtered.length,
                    // مسافة تحت عشان زرار + ما يغطيش آخر كارت
                    padding: const EdgeInsets.only(bottom: 80),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                    ),
                    itemBuilder: (context, index) {
                      final patient = filtered[index];
                      final pendingCount = RequestsStore.instance
                          .pendingCountFor(patient.id);

                      return GestureDetector(
                        onTap: () => context.pushNamed(
                          AppRoutes.patientDetails,
                          pathParameters: {'id': patient.id},
                        ),
                        child: InfoCard(
                          icon: Icons.person,
                          title: patient.name,
                          value: pendingCount > 0
                              ? '$pendingCount ${LocaleKeys.companion_pending.tr()}'
                              : LocaleKeys.companion_allCaughtUp.tr(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog كتابة كود المريض.
/// StatefulWidget لوحده عشان يعمل dispose للـ controller في الوقت الصح
/// (نفس مشكلة الـ Profile اللي فاتت).
class _LinkCodeDialog extends StatefulWidget {
  const _LinkCodeDialog();

  @override
  State<_LinkCodeDialog> createState() => _LinkCodeDialogState();
}

class _LinkCodeDialogState extends State<_LinkCodeDialog> {
  final _controller = TextEditingController();
  String? _error; // رسالة "كود غير صحيح" تحت الخانة

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final result = PatientsStore.instance.linkByCode(_controller.text);

    if (result == LinkResult.notFound) {
      // الـ dialog يفضل مفتوح عشان يصلح الكود
      setState(() => _error = LocaleKeys.linkPatient_notFound.tr());
      return;
    }
    Navigator.pop(context, result); // success أو alreadyLinked
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = _controller.text.trim().isEmpty;

    return AlertDialog(
      title: Text(LocaleKeys.linkPatient_dialogTitle.tr()),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() => _error = null),
        onSubmitted: (_) => isEmpty ? null : _submit(),
        decoration: InputDecoration(
          hintText: 'NG-4821',
          prefixIcon: const Icon(Icons.link),
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // null = اتلغى
          child: Text(LocaleKeys.linkPatient_cancel.tr()),
        ),
        FilledButton(
          onPressed: isEmpty ? null : _submit, // مقفول لو الخانة فاضية
          child: Text(LocaleKeys.linkPatient_link.tr()),
        ),
      ],
    );
  }
}