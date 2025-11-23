import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carhup/features/user/data/models/car_model.dart';

class CarRepository {
  static const String carsCollectionName = 'cars';

  final FirebaseFirestore _firestore;

  CarRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _carsCollection =>
      _firestore.collection(carsCollectionName);

  /// جلب كل العربيات مرة واحدة (لو حابب تستخدمها في مكان ما)
  Future<List<Car>> getCars({bool onlyActive = true}) async {
    try {
      Query<Map<String, dynamic>> query = _carsCollection;

      if (onlyActive) {
        query = query.where('isActive', isEqualTo: true);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] ??= doc.id;
        return Car.fromMap(data);
      }).toList();
    } catch (e) {
      print('🔥 getCars error: $e');
      rethrow;
    }
  }

  /// ✅ ستريم يسمع أي تغيير في العربيات (إضافة / تعديل / حذف)
  Stream<List<Car>> watchCars({bool onlyActive = true}) {
    Query<Map<String, dynamic>> query = _carsCollection;

    if (onlyActive) {
      query = query.where('isActive', isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] ??= doc.id;
        return Car.fromMap(data);
      }).toList();
    });
  }

  /// جلب عربية واحدة بالـ id (مهم للإشعارات)
  Future<Car?> getCarById(String id) async {
    try {
      final doc = await _carsCollection.doc(id).get();
      if (!doc.exists) return null;

      final data = doc.data()!;
      data['id'] ??= doc.id;

      return Car.fromMap(data);
    } catch (e) {
      print('🔥 getCarById error: $e');
      return null;
    }
  }

  /// إضافة عربية جديدة
  Future<void> addCar(Car car) async {
    try {
      final data = car.toMap();

      data['id'] = car.id;
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();

      await _carsCollection.doc(car.id).set(data);
      print('✅ Car added to Firestore with id ${car.id}');
    } catch (e) {
      print('🔥 addCar error: $e');
      rethrow;
    }
  }

  /// تعديل عربية موجودة
  Future<void> updateCar(Car car) async {
    try {
      final data = car.toMap();
      data['id'] = car.id;
      data['updatedAt'] = FieldValue.serverTimestamp();

      await _carsCollection.doc(car.id).update(data);
      print('✅ Car updated in Firestore with id ${car.id}');
    } catch (e) {
      print('🔥 updateCar error: $e');
      rethrow;
    }
  }

  /// حذف عربية
  Future<void> deleteCar(String id) async {
    try {
      await _carsCollection.doc(id).delete();
      print('✅ Car deleted from Firestore with id $id');
    } catch (e) {
      print('🔥 deleteCar error: $e');
      rethrow;
    }
  }
}
