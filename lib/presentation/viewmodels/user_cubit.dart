import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_users_usecase.dart';
import '../../domain/usecases/get_user_by_id_usecase.dart';
import '../state/user_state.dart';

class UserCubit extends Cubit<UserState> {
  final GetUsersUseCase getUsersUseCase;
  final GetUserByIdUseCase getUserByIdUseCase;

  UserCubit({
    required this.getUsersUseCase,
    required this.getUserByIdUseCase,
  }) : super(const UserState());

  /// Load all users
  Future<void> loadUsers() async {
    emit(state.copyWith(isLoading: true, error: null));
    
    try {
      final users = await getUsersUseCase();
      emit(state.copyWith(
        isLoading: false,
        users: users,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load users: $e',
      ));
    }
  }

  /// Load user by ID
  Future<void> loadUserById(String userId) async {
    emit(state.copyWith(isLoading: true, error: null));
    
    try {
      final user = await getUserByIdUseCase(userId);
      emit(state.copyWith(
        isLoading: false,
        selectedUser: user,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load user: $e',
      ));
    }
  }

  /// Select user from the current list
  void selectUser(String userId) {
    final user = state.users.firstWhere(
      (user) => user.id == userId,
      orElse: () => state.users.first,
    );
    emit(state.copyWith(selectedUser: user));
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }

  /// Refresh users
  Future<void> refreshUsers() async {
    await loadUsers();
  }
}
