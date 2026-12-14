part of 'auth_session_bloc.dart';

sealed class AuthSessionState extends Equatable {
  const AuthSessionState();

  @override
  List<Object?> get props => [];
}

/// App just started; we do not know yet. The splash screen is shown.
final class AuthSessionUnknownState extends AuthSessionState {
  const AuthSessionUnknownState();
}

final class AuthSessionAuthenticatedState extends AuthSessionState {
  const AuthSessionAuthenticatedState(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class AuthSessionUnauthenticatedState extends AuthSessionState {
  const AuthSessionUnauthenticatedState();
}
