import 'package:flutter/foundation.dart';
import 'package:mobile_app/data/fake_data.dart';
import 'package:mobile_app/models/patient.dart';

/// نتيجة محاولة ربط مريض بالكود
enum LinkResult { success, notFound, alreadyLinked }

/// المرضى المربوطين بالمرافق ده.
/// مؤقتاً بيدوّر في FakeData، وبعدين هيتبدل بـ Firestore (D1).
class PatientsStore extends ChangeNotifier {
  PatientsStore._(); // constructor خاص: محدش يعمل نسخة تانية
  static final PatientsStore instance = PatientsStore._(); // النسخة الوحيدة

  /// الـ ids بتاعة المرضى المربوطين.
  /// بنبدأ باتنين عشان الـ Dashboard ما يبقاش فاضي في الـ demo.
  final Set<String> _linkedIds = {'p1', 'p2'};

  /// المرضى المربوطين بنفس ترتيبهم في FakeData
  List<Patient> get linked =>
      FakeData.patients.where((p) => _linkedIds.contains(p.id)).toList();

  bool isLinked(String patientId) => _linkedIds.contains(patientId);

  /// بيربط مريض بالكود بتاعه (من الكتابة أو من الـ QR).
  /// "ng-4821 " و "NG-4821" الاتنين بيشتغلوا.
  LinkResult linkByCode(String code) {
    final normalized = code.trim().toUpperCase();

    final patient = FakeData.patients
        .where((p) => p.linkCode.toUpperCase() == normalized)
        .firstOrNull;

    if (patient == null) return LinkResult.notFound;
    if (_linkedIds.contains(patient.id)) return LinkResult.alreadyLinked;

    _linkedIds.add(patient.id);
    notifyListeners(); // الـ Dashboard يتحدث
    return LinkResult.success;
  }
}