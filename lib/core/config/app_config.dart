class AppConfig {
  // ===== بيانات التواصل =====

  /// رقم تليفون المعرض (من غير +)
  static String showroomPhone = '201273658686';

  /// رقم الواتساب (ممكن يبقى نفس الرقم أو مختلف)
  static String whatsappPhone = '201273658686';

  /// دوال التعديل (اللي كان بيطلبها settings_page)
  static void updateShowroomPhone(String phone) {
    showroomPhone = phone;
  }

  static void updateWhatsappPhone(String phone) {
    whatsappPhone = phone;
  }

  static Uri get callUri => Uri(
        scheme: 'tel',
        path: showroomPhone,
      );

  static Uri get whatsappUri =>
      Uri.parse('https://wa.me/$whatsappPhone');

  // ===== بيانات المعرض =====

  /// اسم المعرض
  static const String showroomName = 'CarHub Motors';

  /// عنوان المعرض – عدّله براحتك
  static const String showroomAddress =
      'شارع مثال، الحي العاشر، مدينة نصر، القاهرة، مصر';

  /// إحداثيات موقع المعرض على الخريطة
  static const double showroomLat = 30.0444;
  static const double showroomLng = 31.2357;

  /// لينك Google Maps كسلسلة نصية
  static String get googleMapsUrl =>
      'https://maps.app.goo.gl/PHd9N2W4CUeHuwHDA=$showroomLat,$showroomLng';

  /// نفس اللينك بس كـ Uri
  static Uri get googleMapsUri => Uri.parse(googleMapsUrl);
}
