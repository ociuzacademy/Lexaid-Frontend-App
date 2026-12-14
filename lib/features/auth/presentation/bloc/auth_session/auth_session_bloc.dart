import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/logout_usecase.dart';

part 'auth_session_event.dart';
part 'auth_session_state.dart';

/// App-wide "who is logged in?" bloc. The router listens to it and moves
/// the user between public and private screens.
class AuthSessionBloc extends Bloc<AuthSessionEvent, AuthSessionState> {
  AuthSessionBloc({
    required GetCachedSessionUseCase getCachedSession,
    required LogoutUseCase logout,
    Duration minimumSplashDuration = Duration.zero,
    bool rememberLogin = true,
  })  : _getCachedSession = getCachedSession,
        _logout = logout,
        _minimumSplashDuration = minimumSplashDuration,
        _rememberLogin = rememberLogin,
        super(const AuthSessionUnknownState()) {
    on<AuthSessionStartedEvent>(_onStarted);
    on<AuthSessionLoggedInEvent>(_onLoggedIn);
    on<AuthSessionLogoutRequestedEvent>(_onLogoutRequested);
  }

  final GetCachedSessionUseCase _getCachedSession;
  final LogoutUseCase _logout;
  final Duration _minimumSplashDuration;

  /// true  -> reopen the app straight on Home if a user was saved.
  /// false -> every launch shows Splash, Onboarding, then Login.
  final bool _rememberLogin;

  Future<void> _onStarted(
    AuthSessionStartedEvent event,
    Emitter<AuthSessionState> emit,
  ) async {
    if (!_rememberLogin) {
      // Forget any user saved by an earlier run, so the app always starts
      // logged out and the user signs in again.
      await (
        _logout(const NoParams()),
        Future<void>.delayed(_minimumSplashDuration),
      ).wait;
      emit(const AuthSessionUnauthenticatedState());
      return;
    }
    // Restore the session and keep the splash visible for a minimum time.
    final (result, _) = await (
      _getCachedSession(const NoParams()),
      Future<void>.delayed(_minimumSplashDuration),
    ).wait;
    emit(
      result.fold(
        (_) => const AuthSessionUnauthenticatedState(),
        (user) => user == null
            ? const AuthSessionUnauthenticatedState()
            : AuthSessionAuthenticatedState(user),
      ),
    );
  }

  void _onLoggedIn(
    AuthSessionLoggedInEvent event,
    Emitter<AuthSessionState> emit,
  ) {
    emit(AuthSessionAuthenticatedState(event.user));
  }

  Future<void> _onLogoutRequested(
    AuthSessionLogoutRequestedEvent event,
    Emitter<AuthSessionState> emit,
  ) async {
    // Even if clearing storage fails, the user asked to leave: log them out.
    await _logout(const NoParams());
    emit(const AuthSessionUnauthenticatedState());
  }
}
