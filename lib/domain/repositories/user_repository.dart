import '../entities/user_entity.dart';

/// User repository contract for MVVM pattern
abstract class UserRepository {
  Future<UserEntity> getUserById(String id);
  Future<List<UserEntity>> getUsers();
  Future<UserEntity> updateUser(UserEntity user);
  Future<bool> deleteUser(String id);
}
