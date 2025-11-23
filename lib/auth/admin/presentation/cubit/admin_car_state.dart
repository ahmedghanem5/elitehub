part of 'admin_car_cubit.dart';

abstract class AdminCarState {}

class AdminCarInitial extends AdminCarState {}

class AdminCarLoading extends AdminCarState {}

class AdminCarLoaded extends AdminCarState {
  final List<Car> cars;
  AdminCarLoaded(this.cars);
}

class AdminCarError extends AdminCarState {
  final String message;
  AdminCarError(this.message);
}
