import 'dart:math';

/// طريقة الـ mock (لحد ما فريق الـ EEG يخلص الـ API)
enum FocusMode {
  alwaysFocused, // عمر شاشة التأكيد ما تظهر
  neverFocused, // شاشة التأكيد تظهر كل مرة (مفيد للتجربة)
  random, // نص المرات تقريباً
}

/// بيسأل: "المريض كان مركز وهو بيختار الأمر؟"
///
/// دلوقتي: mock.
/// بعدين: هيبعت request للـ API بتاع فريق الـ EEG ويرجع النتيجة،
/// والشاشات مش هتتغير لأنها بتنادي نفس الدالة.
class FocusService {
  FocusService._();

  /// غيّريها هنا عشان تجربي (مثلاً neverFocused عشان تشوفي شاشة التأكيد كل مرة)
  static FocusMode mode = FocusMode.random;

  static final Random _random = Random();

  static Future<bool> isFocused() async {
    // محاكاة وقت الرد من السيرفر
    await Future.delayed(const Duration(milliseconds: 200));

    return switch (mode) {
      FocusMode.alwaysFocused => true,
      FocusMode.neverFocused => false,
      FocusMode.random => _random.nextBool(),
    };
  }
}
