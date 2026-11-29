import 'package:easy_localization/easy_localization.dart';
import 'package:mobile_app/models/command_request.dart';
/// أمر واحد من أوامر المريض.
///
/// نوعين:
/// - أمر أساسي: ليه titleKey (اسمه من ملفات الترجمة) → المرافق يقدر يخفيه بس.
/// - أمر مخصص: المرافق ضافه بنفسه، ليه titleAr و titleEn → يقدر يخفيه أو يمسحه.
class Command {
  final String id;
  final CommandType category;
  final String iconKey;
  final String? titleKey; // للأوامر الأساسية
  final String? titleAr; // للأوامر المخصصة
  final String? titleEn; // للأوامر المخصصة
  final bool enabled; // false = مخفي عن المريض
  final int order; // الترتيب جوه الفئة (الأصغر الأول)

  const Command({
    required this.id,
    required this.category,
    required this.iconKey,
    this.titleKey,
    this.titleAr,
    this.titleEn,
    this.enabled = true,
    this.order = 0,
  }) : assert(titleKey != null || titleAr != null || titleEn != null);

  /// أمر ضافه المرافق (مش من الأوامر الأساسية)
  bool get isCustom => titleKey == null;

  /// اسم الأمر باللغة الحالية.
  /// الاستخدام: command.titleFor(context.locale.languageCode)
  String titleFor(String languageCode) {
    if (titleKey != null) return titleKey!.tr();
    if (languageCode == 'ar') return titleAr ?? titleEn!;
    return titleEn ?? titleAr!;
  }

  Command copyWith({bool? enabled, int? order}) {
    return Command(
      id: id,
      category: category,
      iconKey: iconKey,
      titleKey: titleKey,
      titleAr: titleAr,
      titleEn: titleEn,
      enabled: enabled ?? this.enabled,
      order: order ?? this.order,
    );
  }

  // ---------- عشان نحفظه في shared_preferences (وبعدين Firestore) ----------

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'iconKey': iconKey,
        'titleKey': titleKey,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'enabled': enabled,
        'order': order,
      };

  factory Command.fromJson(Map<String, dynamic> json) => Command(
        id: json['id'] as String,
        category: CommandType.values.byName(json['category'] as String),
        iconKey: json['iconKey'] as String,
        titleKey: json['titleKey'] as String?,
        titleAr: json['titleAr'] as String?,
        titleEn: json['titleEn'] as String?,
        enabled: json['enabled'] as bool? ?? true,
        order: json['order'] as int? ?? 0,
      );
}

