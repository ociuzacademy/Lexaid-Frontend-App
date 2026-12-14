import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/utils/result.dart';

/// One business action. Call it like a function: `await loginUseCase(params)`.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Used by use cases that need no input.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
