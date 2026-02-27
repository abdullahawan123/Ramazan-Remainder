import '../../domain/entities/user_entity.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final UserEntity? currentUser;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.currentUser,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
    UserEntity? currentUser,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}
