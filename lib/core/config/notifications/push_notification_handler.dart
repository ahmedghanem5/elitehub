import 'package:carhup/auth/admin/data/repositories/car_repository.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'package:carhup/features/user/presentation/pages/user_car_details_page.dart';
import 'package:carhup/features/user/data/models/car_model.dart';

class PushNotificationHandler {
  static Future<void> init({
    required CarRepository carRepository,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    // لما الأبليكشن يفتح من النوتيفيكيشن وهو في الخلفية
    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        _handleMessage(
          message: message,
          carRepository: carRepository,
          navigatorKey: navigatorKey,
        );
      },
    );

    // لما الأبليكشن كان مقفول واتفتح من النوتيفيكيشن
    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(
        message: initialMessage,
        carRepository: carRepository,
        navigatorKey: navigatorKey,
      );
    }
  }

  static Future<void> _handleMessage({
    required RemoteMessage message,
    required CarRepository carRepository,
    required GlobalKey<NavigatorState> navigatorKey,
  }) async {
    final carId = message.data['carId'];
    if (carId == null) return;

    final Car? car = await carRepository.getCarById(carId);
    if (car == null) return;

    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => UserCarDetailsPage(car: car),
      ),
    );
  }
}
