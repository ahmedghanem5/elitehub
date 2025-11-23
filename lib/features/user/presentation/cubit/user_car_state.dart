part of 'user_car_cubit.dart';

enum UserCarSort {
  none,
  priceAsc,
  priceDesc,
  yearDesc,
  mileageAsc,
}

abstract class UserCarState {}

class UserCarInitial extends UserCarState {}

class UserCarLoading extends UserCarState {}

class UserCarLoaded extends UserCarState {
  final List<Car> allCars; // كل العربيات من الريبو
  final List<Car> cars;    // العربيات بعد الفلتر والبحث والترتيب

  final String searchQuery;

  /// null = كل الماركات
  final String? brandFilter;

  /// null = الكل، true = زيرو، false = مستعمل
  final bool? conditionFilter;

  final UserCarSort sortOption;

  // ===== فلترة متقدمة (null = مفيش فلتر) =====
  final int? minPriceFilter;
  final int? maxPriceFilter;

  final int? minMileageFilter;
  final int? maxMileageFilter;

  final int? minYearFilter;
  final int? maxYearFilter;

  UserCarLoaded({
    required this.allCars,
    required this.cars,
    required this.searchQuery,
    required this.brandFilter,
    required this.conditionFilter,
    required this.sortOption,
    required this.minPriceFilter,
    required this.maxPriceFilter,
    required this.minMileageFilter,
    required this.maxMileageFilter,
    required this.minYearFilter,
    required this.maxYearFilter,
  });
}

class UserCarError extends UserCarState {
  final String message;
  UserCarError(this.message);
}
