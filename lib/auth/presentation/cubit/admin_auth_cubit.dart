import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/auth_repository.dart';

enum AdminAuthStatus { initial, loading, authenticated, failure }

class AdminAuthState {
  final AdminAuthStatus status;
  final String? errorMessage;

  const AdminAuthState({
    this.status = AdminAuthStatus.initial,
    this.errorMessage,
  });

  AdminAuthState copyWith({
    AdminAuthStatus? status,
    String? errorMessage,
  }) {
    return AdminAuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class AdminAuthCubit extends Cubit<AdminAuthState> {
  final AuthRepository _authRepository;

  AdminAuthCubit(this._authRepository) : super(const AdminAuthState());

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(state.copyWith(status: AdminAuthStatus.loading, errorMessage: null));

    try {
      await _authRepository.loginAdmin(
        username: username,
        password: password,
      );
      emit(state.copyWith(status: AdminAuthStatus.authenticated));
    } catch (e) {
      emit(
        state.copyWith(
          status: AdminAuthStatus.failure,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    emit(const AdminAuthState());
  }
}
