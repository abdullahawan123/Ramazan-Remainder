import '../../domain/entities/user_entity.dart';

class UserState {
  final bool isLoading;
  final String? error;
  final List<UserEntity> users;
  final UserEntity? selectedUser;

  const UserState({
    this.isLoading = false,
    this.error,
    this.users = const [],
    this.selectedUser,
  });

  UserState copyWith({
    bool? isLoading,
    String? error,
    List<UserEntity>? users,
    UserEntity? selectedUser,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      users: users ?? this.users,
      selectedUser: selectedUser ?? this.selectedUser,
    );
  }
}
