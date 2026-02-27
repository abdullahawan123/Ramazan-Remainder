/// User entity for MVVM pattern
class UserEntity {
  final String id;
  final String email;
  final String name;
  final String? profileImage;

  UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.profileImage,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
