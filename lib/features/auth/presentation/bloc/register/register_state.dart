part of 'register_bloc.dart';

sealed class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object?> get props => [];
}

final class RegisterInitialState extends RegisterState {
  const RegisterInitialState();
}

final class RegisterLoadingState extends RegisterState {
  const RegisterLoadingState();
}

final class RegisterSuccessState extends RegisterState {
  const RegisterSuccessState();
}

final class RegisterFailureState extends RegisterState {
  const RegisterFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
