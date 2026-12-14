import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/repositories/auth_repository.dart';

/// Used on app start to restore the previous session.
class GetCachedSessionUseCase implements UseCase<User?, NoParams> {
  const GetCachedSessionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<User?>> call(NoParams params) => _repository.getCachedSession();
}
