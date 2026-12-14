import 'package:online_complaint_registration/core/error/error_handler.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/repositories/auth_repository.dart';

/// Joins the remote API and the local session storage.
/// Every method is wrapped in `guard`, so nothing is ever thrown.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) =>
      guard(() async {
        final model = await _remote.login(email: email, password: password);
        await _local.cacheSession(model);
        return model.toEntity();
      });

  @override
  Future<Result<void>> register({
    required String fullName,
    required String email,
    required String password,
  }) =>
      guard(
        () => _remote.register(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );

  @override
  Future<Result<User?>> getCachedSession() => guard(() async {
        final model = await _local.getCachedSession();
        return model?.toEntity();
      });

  @override
  Future<Result<void>> logout() => guard(_local.clearSession);
}
