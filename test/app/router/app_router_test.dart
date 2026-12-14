import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/app/router/app_router.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/app_theme.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/login_screen.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/register_screen.dart';
import 'package:online_complaint_registration/features/home/presentation/screens/home_screen.dart';
import 'package:online_complaint_registration/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:online_complaint_registration/features/splash/presentation/screens/splash_screen.dart';

import '../../helpers/mocks.dart';
import '../../helpers/test_data.dart';

/// Checks the wiring: session changes → redirect → the right screen.
void main() {
  late MockAuthSessionBloc session;
  late StreamController<AuthSessionState> sessionStates;
  late GetIt locator;
  late AppRouter appRouter;

  setUpAll(
    () => registerFallbackValue(const AuthSessionLogoutRequestedEvent()),
  );

  setUp(() {
    session = MockAuthSessionBloc();
    sessionStates = StreamController<AuthSessionState>();
    whenListen(
      session,
      sessionStates.stream,
      initialState: const AuthSessionUnknownState(),
    );
    locator = GetIt.asNewInstance()
      ..registerFactory<LoginBloc>(() {
        final bloc = MockLoginBloc();
        when(() => bloc.state).thenReturn(const LoginInitialState());
        return bloc;
      })
      ..registerFactory<RegisterBloc>(() {
        final bloc = MockRegisterBloc();
        when(() => bloc.state).thenReturn(const RegisterInitialState());
        return bloc;
      });
    appRouter = AppRouter(session: session, locator: locator);
  });

  tearDown(() async {
    appRouter.dispose();
    await sessionStates.close();
  });

  Future<void> pumpRouter(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<AuthSessionBloc>.value(
        value: session,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: appRouter.router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> emit(WidgetTester tester, AuthSessionState state) async {
    sessionStates.add(state);
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the splash while the session is unknown',
      (tester) async {
    await pumpRouter(tester);

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('logged out at start → onboarding → login', (tester) async {
    await pumpRouter(tester);
    await emit(tester, const AuthSessionUnauthenticatedState());

    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.byKey(OnboardingScreen.skipButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('login ↔ register: the links switch between the two screens',
      (tester) async {
    await pumpRouter(tester);
    await emit(tester, const AuthSessionUnauthenticatedState());
    await tester.tap(find.byKey(OnboardingScreen.skipButtonKey));
    await tester.pumpAndSettle();

    final signUp = find.text(AppStrings.signUpLink);
    await tester.ensureVisible(signUp);
    await tester.tap(signUp);
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    final signIn = find.text(AppStrings.loginLink);
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('login → home, then logout → login', (tester) async {
    await pumpRouter(tester);
    await emit(tester, const AuthSessionUnauthenticatedState());
    await emit(tester, const AuthSessionAuthenticatedState(TestData.user));

    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.navLogout));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_confirm_button')));
    await tester.pumpAndSettle();
    verify(
      () => session.add(const AuthSessionLogoutRequestedEvent()),
    ).called(1);

    await emit(tester, const AuthSessionUnauthenticatedState());

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
