import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

/// Use case for getting user by ID
class GetUserByIdUseCase {
  final UserRepository repository;

  GetUserByIdUseCase({required this.repository});

  Future<UserEntity> call(String id) async {
    return await repository.getUserById(id);
  }
}
