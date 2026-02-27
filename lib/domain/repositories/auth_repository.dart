import '../entities/user_entity.dart';

/// Authentication repository contract for MVVM pattern
abstract class AuthRepository {
  Future<UserEntity> login(String email, String password);
  Future<UserEntity> register(String email, String password, String name);
  Future<void> logout();
  Future<UserEntity> getCurrentUser();
  Future<bool> isLoggedIn();
}
