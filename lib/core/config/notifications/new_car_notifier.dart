
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:carhup/features/user/data/models/car_model.dart';

class NewCarNotifier {
  // لما تشتغل على موبايل حقيقي استخدم IP الجهاز اللي عليه السيرفر
  static const String _baseUrl = 'http://192.168.1.4:3000';

  static Future<void> send(Car car) async {
    final uri = Uri.parse('$_baseUrl/new-car');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': car.id,                // 👈 مهم علشان نعرف نفتح العربية
              'title': car.title,
              'brand': car.brand,
              'model': car.model,
              'year': car.year.toString(),
              'price': car.price.toString(),
            }),
          )
          .timeout(const Duration(seconds: 5)); // عشان ما يفضلش معلّق

      // بس عشان اللوج
      // ignore: avoid_print
      print('NewCarNotifier → ${response.statusCode}: ${response.body}');
    } on TimeoutException {
      // ignore: avoid_print
      print('NewCarNotifier → timeout (server did not respond)');
    } catch (e, st) {
      // ignore: avoid_print
      print('NewCarNotifier error: $e');
      print(st);
    }
  }
}
