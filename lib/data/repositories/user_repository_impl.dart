import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  @override
  Future<UserEntity> getUserById(String id) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    return UserModel(
      id: id,
      email: 'user$id@example.com',
      name: 'User $id',
    );
  }

  @override
  Future<List<UserEntity>> getUsers() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    return [
      UserModel(id: '1', email: 'user1@example.com', name: 'User One'),
      UserModel(id: '2', email: 'user2@example.com', name: 'User Two'),
      UserModel(id: '3', email: 'user3@example.com', name: 'User Three'),
    ];
  }

  @override
  Future<UserEntity> updateUser(UserEntity user) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    return UserModel(
      id: user.id,
      email: user.email,
      name: user.name,
      profileImage: user.profileImage,
    );
  }

  @override
  Future<bool> deleteUser(String id) async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
