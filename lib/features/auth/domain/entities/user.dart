import 'package:equatable/equatable.dart';

/// A signed-in citizen. Pure Dart: knows nothing about JSON or Flutter.
class User extends Equatable {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  final int id;
  final String fullName;
  final String email;
  final String role;

  @override
  List<Object?> get props => [id, fullName, email, role];
}
