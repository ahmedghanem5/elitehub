import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:carhup/features/user/data/models/car_model.dart';

class FavoritesState {
  final Set<String> favoriteIds;

  const FavoritesState(this.favoriteIds);
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(const FavoritesState({})) {
    _loadFromPrefs();
  }

  static const _prefsKey = 'favorite_car_ids';

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_prefsKey) ?? [];
    emit(FavoritesState(list.toSet()));
  }

  Future<void> _saveToPrefs(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, ids.toList());
  }

  bool isFavorite(String carId) {
    return state.favoriteIds.contains(carId);
  }

  Future<void> toggleFavorite(Car car) async {
    final current = Set<String>.from(state.favoriteIds);
    if (current.contains(car.id)) {
      current.remove(car.id);
    } else {
      current.add(car.id);
    }
    emit(FavoritesState(current));
    await _saveToPrefs(current);
  }

  /// ترجع العربيات اللي في المفضّلة من الليست الكاملة
  List<Car> getFavoriteCars(List<Car> allCars) {
    return allCars
        .where((car) => state.favoriteIds.contains(car.id))
        .toList();
  }
}
