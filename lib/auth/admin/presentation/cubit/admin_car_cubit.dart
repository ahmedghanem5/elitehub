import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:carhup/auth/admin/data/repositories/car_repository.dart';
import 'package:carhup/features/user/data/models/car_model.dart';

part 'admin_car_state.dart';

class AdminCarCubit extends Cubit<AdminCarState> {
  final CarRepository repo;

  AdminCarCubit(this.repo) : super(AdminCarInitial());

  Future<void> loadCars() async {
    emit(AdminCarLoading());
    try {
      final cars = await repo.getCars();
      emit(AdminCarLoaded(cars));
    } catch (e) {
      emit(AdminCarError(e.toString()));
    }
  }

  /// إضافة عربية جديدة + رفع الصور على Firebase Storage
  Future<void> addCar(Car car) async {
    emit(AdminCarLoading());
    try {
      // 1) نرفع الصور ونجيب اللينكات
      final uploadedImages = await _uploadImagesForCar(car);

      // 2) نحدّث موديل العربية باللينكات بدلاً من مسارات الجهاز
      final carWithUrls = car.copyWith(images: uploadedImages);

      // 3) نحفظ في Firestore
      await repo.addCar(carWithUrls);

      // 4) نعمل ريفرش لليستة
      await loadCars();
    } catch (e) {
      emit(AdminCarError(e.toString()));
    }
  }

  /// تعديل عربية موجودة + تحديث الصور لو في صور جديدة من الجهاز
  Future<void> updateCar(Car car) async {
    emit(AdminCarLoading());
    try {
      final uploadedImages = await _uploadImagesForCar(car);
      final carWithUrls = car.copyWith(images: uploadedImages);

      await repo.updateCar(carWithUrls);
      await loadCars();
    } catch (e) {
      emit(AdminCarError(e.toString()));
    }
  }

  Future<void> deleteCar(String id) async {
    emit(AdminCarLoading());
    try {
      await repo.deleteCar(id);
      await loadCars();
    } catch (e) {
      emit(AdminCarError(e.toString()));
    }
  }

  /// رفع صور العربية على Firebase Storage
  ///
  /// أي صورة path بتاعها يبدأ بـ http هنسيبها زي ما هي (يعني مرفوعة قبل كده)
  /// وأي path محلي هنرفعه ونرجّع لينك الـ download.
  Future<List<String>> _uploadImagesForCar(Car car) async {
    final storage = FirebaseStorage.instance;
    final List<String> result = [];

    for (var i = 0; i < car.images.length; i++) {
      final path = car.images[i];

      // لو الصورة أصلاً لينك http → نسيبها زي ما هي
      if (path.startsWith('http')) {
        result.add(path);
        continue;
      }

      final file = File(path);
      if (!await file.exists()) {
        // لو الملف مش موجود نتجاهله
        continue;
      }

      final ref = storage
          .ref()
          .child('cars_images/${car.id}/image_$i.jpg'); // تقدر تغيّر المسار لو حابب

      final uploadTask = await ref.putFile(file);
      final url = await uploadTask.ref.getDownloadURL();
      result.add(url);
    }

    return result;
  }
}
