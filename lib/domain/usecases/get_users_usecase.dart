import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

/// Use case for getting users
class GetUsersUseCase {
  final UserRepository repository;

  GetUsersUseCase({required this.repository});

  Future<List<UserEntity>> call() async {
    return await repository.getUsers();
  }
}
