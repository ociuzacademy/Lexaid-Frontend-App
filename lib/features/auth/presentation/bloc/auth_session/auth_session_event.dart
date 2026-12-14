part of 'auth_session_bloc.dart';

sealed class AuthSessionEvent extends Equatable {
  const AuthSessionEvent();

  @override
  List<Object?> get props => [];
}

/// Sent once from bootstrap: restore the saved session.
final class AuthSessionStartedEvent extends AuthSessionEvent {
  const AuthSessionStartedEvent();
}

/// Sent by the login screen after a successful login.
final class AuthSessionLoggedInEvent extends AuthSessionEvent {
  const AuthSessionLoggedInEvent(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class AuthSessionLogoutRequestedEvent extends AuthSessionEvent {
  const AuthSessionLogoutRequestedEvent();
}
