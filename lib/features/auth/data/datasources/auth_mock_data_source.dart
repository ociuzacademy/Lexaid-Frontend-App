import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';

/// Fake backend used when `AppConfig.useMockData` is true.
///
/// - Any email + password logs in, except [wrongPassword].
/// - Registering [takenEmail] fails like the real API does.
class AuthMockDataSource implements AuthRemoteDataSource {
  const AuthMockDataSource({this.delay = const Duration(milliseconds: 600)});

  static const String wrongPassword = 'wrong-password';
  static const String takenEmail = 'taken@example.com';
  static const int mockUserId = 1;

  final Duration delay;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (password == wrongPassword) {
      throw const ServerException(
        statusCode: 401,
        message: 'Invalid email or password',
      );
    }
    return UserModel(
      id: mockUserId,
      fullName: email.split('@').first,
      email: email,
      role: UserModel.defaultRole,
    );
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    if (email == takenEmail) {
      throw const ServerException(
        statusCode: 400,
        message: 'user with this email already exists.',
      );
    }
  }
}
