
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
