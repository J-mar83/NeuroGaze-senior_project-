import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:mobile_app/themes/assets_app.dart';

// كل أيقونة ليها مفتاح نصي. ده هيخلي المرافق يختار أيقونة لأمر جديد،
// وبعدين الباك إند يخزن المفتاح بس.
const Map<String, String> _commandIcons = {
  'water': AssetsApp.water,
  'food': AssetsApp.food,
  'toilet': AssetsApp.toilet,
  'air': AssetsApp.air,
  'medicine': AssetsApp.medicine,
  'pain': AssetsApp.pain,
  'doctor':AssetsApp.doctor,
  'pillow': AssetsApp.pillow,
  'blanket': AssetsApp.blanket,
  'light': AssetsApp.light,
  'temperature':AssetsApp.temperature,
  'yes': AssetsApp.yes,
  'no': AssetsApp.no,
  'thanks': AssetsApp.thanks,
  'family': AssetsApp.family,
  'shawer':AssetsApp.shawer,
};
// لو الأمر ملوش صورة، نرجّع اللوجو بدل null عشان التطبيق ما يقعش
String commandIcon(String key) => _commandIcons[key] ?? AssetsApp.logo;
/// كل مفاتيح الأيقونات المتاحة (المرافق بيختار منها لما يضيف أمر جديد)
List<String> get commandIconKeys => _commandIcons.keys.toList();


// ---------- صور من الجهاز ----------
// الأمر اللي صورته من الجهاز، الـ iconKey بتاعه بيبدأ بـ "file:"
// مثلاً: "file:/data/user/0/.../command_photos/cmd_171234.jpg"

const String _photoPrefix = 'file:';

/// الـ iconKey ده صورة من الجهاز؟
bool isPhotoIcon(String key) => key.startsWith(_photoPrefix);

/// فولدر صور الأوامر على الجهاز (بيتملى مرة واحدة في main عن طريق
/// CommandPhotoService.init()). بنخزن اسم الملف بس مش المسار كامل،
/// لأن مسار فولدر التطبيق ممكن يتغير (خصوصاً على iOS بعد التحديث).
String? commandPhotosDir;

/// يحوّل اسم ملف الصورة لـ iconKey  →  "file:cmd_123.jpg"
String photoIconKey(String fileName) => '$_photoPrefix$fileName';

/// المسار الكامل للصورة من الـ iconKey (null لو مش صورة)
String? photoPathOf(String key) {
  if (!isPhotoIcon(key) || commandPhotosDir == null) return null;
  return '$commandPhotosDir/${key.substring(_photoPrefix.length)}';
}

/// الصورة اللي بتتعرض لأي أمر (أيقونة جاهزة أو صورة من الجهاز).
/// الاستخدام: Image(image: commandImage(command.iconKey))
ImageProvider commandImage(String key) {
  if (isPhotoIcon(key)) {
    final path = photoPathOf(key);
    final file = path == null ? null : File(path);
    // لو الصورة اتمسحت من الجهاز، نعرض اللوجو بدل ما التطبيق يقع
    return (file != null && file.existsSync())
        ? FileImage(file)
        : const AssetImage(AssetsApp.logo);
  }
  return AssetImage(commandIcon(key));
}

