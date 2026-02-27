import '../../models/user_model.dart';

/// Remote data source for user data
class UserRemoteDataSource {
  Future<List<UserModel>> getUsers() async {
    // Implement actual API call
    await Future.delayed(const Duration(seconds: 2));
    return [
      UserModel(id: '1', email: 'user1@example.com', name: 'User One'),
      UserModel(id: '2', email: 'user2@example.com', name: 'User Two'),
    ];
  }

  Future<UserModel> getUserById(String id) async {
    // Implement actual API call
    await Future.delayed(const Duration(seconds: 1));
    return UserModel(
      id: id,
      email: 'user$id@example.com',
      name: 'User $id',
    );
  }
}
