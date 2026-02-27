import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import '../state/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit({required this.authRepository, required repository})
      : super(const AuthState());

  /// Login user
  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final user = await authRepository.login(email, password);
      emit(state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        currentUser: user,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Login failed: $e',
        isAuthenticated: false,
      ));
    }
  }

  /// Register user
  Future<void> register(String email, String password, String name) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final user = await authRepository.register(email, password, name);
      emit(state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        currentUser: user,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Registration failed: $e',
        isAuthenticated: false,
      ));
    }
  }

  /// Logout user
  Future<void> logout() async {
    emit(state.copyWith(isLoading: true));

    try {
      await authRepository.logout();
      emit(const AuthState());
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Logout failed: $e',
      ));
    }
  }

  /// Check authentication status
  Future<void> checkAuthStatus() async {
    emit(state.copyWith(isLoading: true));

    try {
      final isLoggedIn = await authRepository.isLoggedIn();
      if (isLoggedIn) {
        final user = await authRepository.getCurrentUser();
        emit(state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          currentUser: user,
        ));
      } else {
        emit(state.copyWith(
          isLoading: false,
          isAuthenticated: false,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Auth check failed: $e',
      ));
    }
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}
