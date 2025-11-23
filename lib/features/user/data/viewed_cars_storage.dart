import 'package:shared_preferences/shared_preferences.dart';

class ViewedCarsStorage {
  static const _key = 'viewed_cars_ids';

  /// تحميل قائمة آخر العربيات اللي اليوزر شافها (IDs)
  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  /// إضافة عربية للهستوري (بنخليها في أول الليست – آخر حاجة فوق)
  static Future<void> add(String carId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? [];

    // لو موجودة قبل كده نشيلها ونضيفها في الأول
    current.remove(carId);
    current.insert(0, carId);

    // نخلي مثلاً آخر 10 بس
    if (current.length > 10) {
      current.removeRange(10, current.length);
    }

    await prefs.setStringList(_key, current);
  }
}
