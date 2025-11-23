import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:carhup/auth/admin/data/repositories/car_repository.dart';
import 'package:carhup/features/user/data/models/car_model.dart';

part 'user_car_state.dart';

class UserCarCubit extends Cubit<UserCarState> {
  final CarRepository repo;
  StreamSubscription<List<Car>>? _carsSub;

  UserCarCubit(this.repo) : super(UserCarInitial());

  /// ✅ بدل ما تجيب مرة واحدة بس، دلوقتي بتسمع لأي تغيير في Firestore
  Future<void> loadCars() async {
    emit(UserCarLoading());

    // لو فيه اشتراك قديم، الغِه
    await _carsSub?.cancel();

    _carsSub = repo.watchCars().listen(
      (cars) {
        _updateCarsWithNewList(cars);
      },
      onError: (e) {
        emit(UserCarError(e.toString()));
      },
    );
  }

  void _updateCarsWithNewList(List<Car> allCars) {
    final current = state;

    // لو مفيش state جاهز، اعرض كل العربيات زي ما هي
    if (current is! UserCarLoaded) {
      emit(
        UserCarLoaded(
          allCars: allCars,
          cars: allCars,
          searchQuery: '',
          brandFilter: null,
          conditionFilter: null,
          sortOption: UserCarSort.none,
          minPriceFilter: null,
          maxPriceFilter: null,
          minMileageFilter: null,
          maxMileageFilter: null,
          minYearFilter: null,
          maxYearFilter: null,
        ),
      );
      return;
    }

    // لو فيه فلاتر/بحث قديم، نحافظ عليهم ونطبّقهم على الليست الجديدة
    final s = current;

    final filtered = _filterAndSort(
      allCars: allCars,
      searchQuery: s.searchQuery,
      brandFilter: s.brandFilter,
      conditionFilter: s.conditionFilter,
      sortOption: s.sortOption,
      minPriceFilter: s.minPriceFilter,
      maxPriceFilter: s.maxPriceFilter,
      minMileageFilter: s.minMileageFilter,
      maxMileageFilter: s.maxMileageFilter,
      minYearFilter: s.minYearFilter,
      maxYearFilter: s.maxYearFilter,
    );

    emit(
      UserCarLoaded(
        allCars: allCars,
        cars: filtered,
        searchQuery: s.searchQuery,
        brandFilter: s.brandFilter,
        conditionFilter: s.conditionFilter,
        sortOption: s.sortOption,
        minPriceFilter: s.minPriceFilter,
        maxPriceFilter: s.maxPriceFilter,
        minMileageFilter: s.minMileageFilter,
        maxMileageFilter: s.maxMileageFilter,
        minYearFilter: s.minYearFilter,
        maxYearFilter: s.maxYearFilter,
      ),
    );
  }

  /// تساعدنا نلاقي عربية معينة بالـ id (مهم للنوتيفيكيشن)
  Car? getCarById(String id) {
    final s = state;
    if (s is! UserCarLoaded) return null;
    try {
      return s.allCars.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  void applySearch(String query) {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: query,
      brandFilter: s.brandFilter,
      conditionFilter: s.conditionFilter,
      sortOption: s.sortOption,
      minPriceFilter: s.minPriceFilter,
      maxPriceFilter: s.maxPriceFilter,
      minMileageFilter: s.minMileageFilter,
      maxMileageFilter: s.maxMileageFilter,
      minYearFilter: s.minYearFilter,
      maxYearFilter: s.maxYearFilter,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: query,
        brandFilter: s.brandFilter,
        conditionFilter: s.conditionFilter,
        sortOption: s.sortOption,
        minPriceFilter: s.minPriceFilter,
        maxPriceFilter: s.maxPriceFilter,
        minMileageFilter: s.minMileageFilter,
        maxMileageFilter: s.maxMileageFilter,
        minYearFilter: s.minYearFilter,
        maxYearFilter: s.maxYearFilter,
        cars: filtered,
      ),
    );
  }

  void applyBrandFilter(String? brand) {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: s.searchQuery,
      brandFilter: brand,
      conditionFilter: s.conditionFilter,
      sortOption: s.sortOption,
      minPriceFilter: s.minPriceFilter,
      maxPriceFilter: s.maxPriceFilter,
      minMileageFilter: s.minMileageFilter,
      maxMileageFilter: s.maxMileageFilter,
      minYearFilter: s.minYearFilter,
      maxYearFilter: s.maxYearFilter,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: s.searchQuery,
        brandFilter: brand,
        conditionFilter: s.conditionFilter,
        sortOption: s.sortOption,
        minPriceFilter: s.minPriceFilter,
        maxPriceFilter: s.maxPriceFilter,
        minMileageFilter: s.minMileageFilter,
        maxMileageFilter: s.maxMileageFilter,
        minYearFilter: s.minYearFilter,
        maxYearFilter: s.maxYearFilter,
        cars: filtered,
      ),
    );
  }

  void applyConditionFilter(bool? conditionIsNew) {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: s.searchQuery,
      brandFilter: s.brandFilter,
      conditionFilter: conditionIsNew,
      sortOption: s.sortOption,
      minPriceFilter: s.minPriceFilter,
      maxPriceFilter: s.maxPriceFilter,
      minMileageFilter: s.minMileageFilter,
      maxMileageFilter: s.maxMileageFilter,
      minYearFilter: s.minYearFilter,
      maxYearFilter: s.maxYearFilter,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: s.searchQuery,
        brandFilter: s.brandFilter,
        conditionFilter: conditionIsNew,
        sortOption: s.sortOption,
        minPriceFilter: s.minPriceFilter,
        maxPriceFilter: s.maxPriceFilter,
        minMileageFilter: s.minMileageFilter,
        maxMileageFilter: s.maxMileageFilter,
        minYearFilter: s.minYearFilter,
        maxYearFilter: s.maxYearFilter,
        cars: filtered,
      ),
    );
  }

  void applySort(UserCarSort sort) {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: s.searchQuery,
      brandFilter: s.brandFilter,
      conditionFilter: s.conditionFilter,
      sortOption: sort,
      minPriceFilter: s.minPriceFilter,
      maxPriceFilter: s.maxPriceFilter,
      minMileageFilter: s.minMileageFilter,
      maxMileageFilter: s.maxMileageFilter,
      minYearFilter: s.minYearFilter,
      maxYearFilter: s.maxYearFilter,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: s.searchQuery,
        brandFilter: s.brandFilter,
        conditionFilter: s.conditionFilter,
        sortOption: sort,
        minPriceFilter: s.minPriceFilter,
        maxPriceFilter: s.maxPriceFilter,
        minMileageFilter: s.minMileageFilter,
        maxMileageFilter: s.maxMileageFilter,
        minYearFilter: s.minYearFilter,
        maxYearFilter: s.maxYearFilter,
        cars: filtered,
      ),
    );
  }

  /// تعيين الفلترة المتقدمة
  void setAdvancedFilters({
    int? minPrice,
    int? maxPrice,
    int? minMileage,
    int? maxMileage,
    int? minYear,
    int? maxYear,
  }) {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: s.searchQuery,
      brandFilter: s.brandFilter,
      conditionFilter: s.conditionFilter,
      sortOption: s.sortOption,
      minPriceFilter: minPrice,
      maxPriceFilter: maxPrice,
      minMileageFilter: minMileage,
      maxMileageFilter: maxMileage,
      minYearFilter: minYear,
      maxYearFilter: maxYear,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: s.searchQuery,
        brandFilter: s.brandFilter,
        conditionFilter: s.conditionFilter,
        sortOption: s.sortOption,
        minPriceFilter: minPrice,
        maxPriceFilter: maxPrice,
        minMileageFilter: minMileage,
        maxMileageFilter: maxMileage,
        minYearFilter: minYear,
        maxYearFilter: maxYear,
        cars: filtered,
      ),
    );
  }

  /// مسح الفلاتر المتقدمة فقط
  void clearAdvancedFilters() {
    if (state is! UserCarLoaded) return;
    final s = state as UserCarLoaded;

    final filtered = _filterAndSort(
      allCars: s.allCars,
      searchQuery: s.searchQuery,
      brandFilter: s.brandFilter,
      conditionFilter: s.conditionFilter,
      sortOption: s.sortOption,
      minPriceFilter: null,
      maxPriceFilter: null,
      minMileageFilter: null,
      maxMileageFilter: null,
      minYearFilter: null,
      maxYearFilter: null,
    );

    emit(
      UserCarLoaded(
        allCars: s.allCars,
        searchQuery: s.searchQuery,
        brandFilter: s.brandFilter,
        conditionFilter: s.conditionFilter,
        sortOption: s.sortOption,
        minPriceFilter: null,
        maxPriceFilter: null,
        minMileageFilter: null,
        maxMileageFilter: null,
        minYearFilter: null,
        maxYearFilter: null,
        cars: filtered,
      ),
    );
  }

  List<Car> _filterAndSort({
    required List<Car> allCars,
    required String searchQuery,
    required String? brandFilter,
    required bool? conditionFilter,
    required UserCarSort sortOption,
    required int? minPriceFilter,
    required int? maxPriceFilter,
    required int? minMileageFilter,
    required int? maxMileageFilter,
    required int? minYearFilter,
    required int? maxYearFilter,
  }) {
    var list = List<Car>.from(allCars);

    // بحث
    if (searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list.where((c) {
        return c.title.toLowerCase().contains(q) ||
            c.brand.toLowerCase().contains(q) ||
            c.model.toLowerCase().contains(q);
      }).toList();
    }

    // فلتر الماركة
    if (brandFilter != null) {
      list = list.where((c) => c.brand == brandFilter).toList();
    }

    // فلتر الحالة
    if (conditionFilter != null) {
      list = list.where((c) => c.isNew == conditionFilter).toList();
    }

    // فلتر السعر
    if (minPriceFilter != null) {
      list = list.where((c) => c.price >= minPriceFilter).toList();
    }
    if (maxPriceFilter != null) {
      list = list.where((c) => c.price <= maxPriceFilter).toList();
    }

    // فلتر الكيلومتر
    if (minMileageFilter != null) {
      list = list.where((c) => c.mileage >= minMileageFilter).toList();
    }
    if (maxMileageFilter != null) {
      list = list.where((c) => c.mileage <= maxMileageFilter).toList();
    }

    // فلتر سنة الموديل
    if (minYearFilter != null) {
      list = list.where((c) => c.year >= minYearFilter).toList();
    }
    if (maxYearFilter != null) {
      list = list.where((c) => c.year <= maxYearFilter).toList();
    }

    // ترتيب
    switch (sortOption) {
      case UserCarSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case UserCarSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case UserCarSort.yearDesc:
        list.sort((a, b) => b.year.compareTo(a.year));
        break;
      case UserCarSort.mileageAsc:
        list.sort((a, b) => a.mileage.compareTo(b.mileage));
        break;
      case UserCarSort.none:
        break;
    }

    return list;
  }

  @override
  Future<void> close() async {
    await _carsSub?.cancel();
    return super.close();
  }
}
