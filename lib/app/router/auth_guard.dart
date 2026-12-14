import 'package:online_complaint_registration/app/router/app_routes.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';

/// Decides where the user may go. Returns the path to redirect to, or null
/// to stay on [location]. Pure function: easy to unit test.
///
/// - Unknown session        → splash only.
/// - Logged out             → public screens. Coming from the splash we show
///                            onboarding; coming from a private screen
///                            (logout) we show login.
/// - Logged in              → never splash or public screens.
String? authGuard(AuthSessionState session, String location) {
  final isSplash = location == AppRoutes.splash;
  final isPublic = AppRoutes.publicRoutes.contains(location);
  return switch (session) {
    AuthSessionUnknownState() => isSplash ? null : AppRoutes.splash,
    AuthSessionUnauthenticatedState() => isPublic
        ? null
        : isSplash
            ? AppRoutes.onboarding
            : AppRoutes.login,
    AuthSessionAuthenticatedState() =>
      isSplash || isPublic ? AppRoutes.home : null,
  };
}
