import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';

/// [User] plus JSON knowledge.
///
/// Note: the login API also returns the password. We deliberately ignore it,
/// so it is never kept in memory or saved on the device.
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.role,
  });

  /// Parses the login response (`JsonUrl.userLogin`):
  /// `{ "message", "id", "role", "email", "password", "username" }`.
  factory UserModel.fromLoginJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        fullName: json['username'] as String? ?? '',
        email: json['email'] as String,
        role: json['role'] as String? ?? defaultRole,
      );

  /// Parses the session saved by [toJson].
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        fullName: json['full_name'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
      );

  factory UserModel.fromEntity(User user) => UserModel(
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
      );

  static const String defaultRole = 'user';

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'role': role,
      };

  User toEntity() => User(id: id, fullName: fullName, email: email, role: role);
}
