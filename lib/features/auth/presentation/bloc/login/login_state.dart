part of 'login_bloc.dart';

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

final class LoginInitialState extends LoginState {
  const LoginInitialState();
}

final class LoginLoadingState extends LoginState {
  const LoginLoadingState();
}

final class LoginSuccessState extends LoginState {
  const LoginSuccessState(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class LoginFailureState extends LoginState {
  const LoginFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
