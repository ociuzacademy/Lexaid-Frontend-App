import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/error/failures.dart';

/// Either a success value ([Ok]) or a [Failure] ([Err]).
///
/// Use `fold` to handle both cases without try/catch:
/// `result.fold((failure) => showError(failure), (user) => goHome(user));`
sealed class Result<T> extends Equatable {
  const Result();

  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk);

  bool get isOk => this is Ok<T>;
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;

  @override
  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) =>
      onOk(value);

  @override
  List<Object?> get props => [value];
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;

  @override
  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) =>
      onErr(failure);

  @override
  List<Object?> get props => [failure];
}
