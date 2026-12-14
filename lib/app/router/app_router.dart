import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:online_complaint_registration/app/router/app_routes.dart';
import 'package:online_complaint_registration/app/router/auth_guard.dart';
import 'package:online_complaint_registration/app/router/stream_listenable.dart';
import 'package:online_complaint_registration/features/about/presentation/screens/about_screen.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/login_screen.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/register_screen.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/complaint_details_screen.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/my_complaints_screen.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/register_grievance_screen.dart';
import 'package:online_complaint_registration/features/home/presentation/screens/home_screen.dart';
import 'package:online_complaint_registration/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:online_complaint_registration/features/splash/presentation/screens/splash_screen.dart';

/// Wires every screen together. This is the ONLY place where features meet:
/// it gives each screen its bloc (from get_it) and plain callbacks.
class AppRouter {
  AppRouter({required AuthSessionBloc session, required GetIt locator})
      : _session = session,
        _locator = locator,
        _refresh = StreamListenable(session.stream);

  static const Duration _aboutTransition = Duration(milliseconds: 600);

  final AuthSessionBloc _session;
  final GetIt _locator;
  final StreamListenable _refresh;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _refresh,
    redirect: (context, state) =>
        authGuard(_session.state, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) =>
            OnboardingScreen(onFinished: () => context.go(AppRoutes.login)),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => BlocProvider(
          create: (_) => _locator<LoginBloc>(),
          child: LoginScreen(
            onRegisterTap: () => context.go(AppRoutes.register),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => BlocProvider(
          create: (_) => _locator<RegisterBloc>(),
          child: RegisterScreen(
            onRegistered: () => context.go(AppRoutes.login),
            onLoginTap: () => context.go(AppRoutes.login),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => HomeScreen(
          onRegisterGrievance: () =>
              _push(context, AppRoutes.registerGrievance),
          onViewStatus: () => _push(context, AppRoutes.myComplaints),
          onFeedback: () => _push(context, AppRoutes.feedback),
          onAboutUs: () => _push(context, AppRoutes.aboutUs),
          onLogoutConfirmed: () =>
              _session.add(const AuthSessionLogoutRequestedEvent()),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.aboutUsSegment,
            pageBuilder: (context, state) => CustomTransitionPage<void>(
              key: state.pageKey,
              transitionDuration: _aboutTransition,
              child: AboutScreen(onBack: () => context.pop()),
              transitionsBuilder: (context, animation, _, child) =>
                  FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.feedbackSegment,
            builder: (context, state) => BlocProvider(
              create: (_) => _locator<FeedbackBloc>(),
              child: FeedbackScreen(
                userId: _currentUserId,
                onSubmitted: () => context.pop(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.registerGrievanceSegment,
            builder: (context, state) => BlocProvider(
              create: (_) => _locator<RegisterGrievanceBloc>(),
              child: RegisterGrievanceScreen(
                userId: _currentUserId,
                onSubmitted: () =>
                    context.pushReplacement(AppRoutes.myComplaints),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.myComplaintsSegment,
            builder: (context, state) => BlocProvider(
              create: (_) => _locator<MyComplaintsBloc>(),
              child: MyComplaintsScreen(
                userId: _currentUserId,
                onComplaintTap: (complaint) => unawaited(
                  context.push<void>(
                    AppRoutes.complaintDetails,
                    extra: complaint,
                  ),
                ),
              ),
            ),
            routes: [
              GoRoute(
                path: AppRoutes.complaintDetailsSegment,
                // Opened without a complaint (e.g. a deep link): go to list.
                redirect: (context, state) =>
                    state.extra is Complaint ? null : AppRoutes.myComplaints,
                builder: (context, state) => ComplaintDetailsScreen(
                  complaint: state.extra! as Complaint,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  /// Private routes are only reachable when logged in (see [authGuard]).
  int get _currentUserId => switch (_session.state) {
        AuthSessionAuthenticatedState(:final user) => user.id,
        AuthSessionUnknownState() || AuthSessionUnauthenticatedState() => 0,
      };

  void _push(BuildContext context, String location) =>
      unawaited(context.push<void>(location));

  void dispose() {
    router.dispose();
    _refresh.dispose();
  }
}
