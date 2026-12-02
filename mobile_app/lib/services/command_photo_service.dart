import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:mobile_app/models/command_icons.dart';
import 'package:path_provider/path_provider.dart';

/// صور الأوامر اللي المرافق بيختارها من الجهاز.
///
/// image_picker بيحط الصورة في فولدر مؤقت (cache) ممكن يتمسح،
/// فبننسخها لفولدر التطبيق الدائم: Documents/command_photos/
class CommandPhotoService {
  CommandPhotoService._();

  /// تتنادى مرة واحدة في main قبل runApp:
  /// بتجهز الفولدر وتحفظ مساره عشان commandImage تقدر تعرض الصور.
  static Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory('${docs.path}/command_photos');
    if (!folder.existsSync()) await folder.create(recursive: true);
    commandPhotosDir = folder.path;
  }

  /// يفتح المعرض، ينسخ الصورة، ويرجّع iconKey ("file:...").
  /// null لو المرافق رجع من غير ما يختار.
  static Future<String?> pickFromGallery() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600, // صغيرة كفاية للزرار، وما تاخدش مساحة
      maxHeight: 600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    if (commandPhotosDir == null) await init();

    final extension = picked.path.split('.').last;
    final name = 'cmd_${DateTime.now().millisecondsSinceEpoch}.$extension';
    await File(picked.path).copy('$commandPhotosDir/$name');

    return photoIconKey(name); // اسم الملف بس
  }

  /// يمسح الصورة من الجهاز (لو الـ iconKey صورة، غير كده مش بيعمل حاجة)
  static Future<void> delete(String iconKey) async {
    final path = photoPathOf(iconKey);
    if (path == null) return;
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }
}
