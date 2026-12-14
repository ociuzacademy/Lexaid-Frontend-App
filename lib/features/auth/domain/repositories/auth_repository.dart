import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';

/// What the auth feature needs, without saying HOW it is done.
abstract interface class AuthRepository {
  /// Logs in and saves the session on the device.
  Future<Result<User>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String password,
  });

  /// The user saved by the last successful login, or null.
  Future<Result<User?>> getCachedSession();

  Future<Result<void>> logout();
}
