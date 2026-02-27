import '../../models/user_model.dart';

/// Local data source for user data
class UserLocalDataSource {
  Future<void> cacheUsers(List<UserModel> users) async {
    // Implement local caching
  }

  Future<List<UserModel>> getCachedUsers() async {
    // Implement getting cached data
    return [];
  }
}
