import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/repositories/auth_repository.dart';

final class RegisterParams extends Equatable {
  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String email;
  final String password;

  @override
  List<Object?> get props => [fullName, email, password];
}

/// Business rules: the name is trimmed and inner spaces collapsed, the email
/// is trimmed and lower-cased. The password is sent exactly as typed.
class RegisterUseCase implements UseCase<void, RegisterParams> {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  static final RegExp _manySpaces = RegExp(r'\s+');

  @override
  Future<Result<void>> call(RegisterParams params) => _repository.register(
        fullName: params.fullName.trim().replaceAll(_manySpaces, ' '),
        email: params.email.trim().toLowerCase(),
        password: params.password,
      );
}
