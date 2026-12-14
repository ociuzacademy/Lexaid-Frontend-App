import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/login_screen.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockLoginBloc loginBloc;
  late MockAuthSessionBloc sessionBloc;
  var registerTaps = 0;

  setUpAll(
    () => registerFallbackValue(
      const LoginSubmittedEvent(email: '', password: ''),
    ),
  );

  setUp(() {
    loginBloc = MockLoginBloc();
    sessionBloc = MockAuthSessionBloc();
    registerTaps = 0;
    when(() => loginBloc.state).thenReturn(const LoginInitialState());
    when(() => sessionBloc.state)
        .thenReturn(const AuthSessionUnauthenticatedState());
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider<LoginBloc>.value(value: loginBloc),
            BlocProvider<AuthSessionBloc>.value(value: sessionBloc),
          ],
          child: LoginScreen(onRegisterTap: () => registerTaps++),
        ),
      );

  testWidgets('shows validation errors when submitting an empty form',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(LoginScreen.submitButtonKey));
    await tester.pump();

    expect(find.text(AppStrings.emailRequired), findsOneWidget);
    expect(find.text(AppStrings.passwordRequired), findsOneWidget);
    verifyNever(() => loginBloc.add(any()));
  });

  testWidgets('valid submit dispatches LoginSubmittedEvent', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.byKey(LoginScreen.emailFieldKey),
      TestData.email,
    );
    await tester.enterText(
      find.byKey(LoginScreen.passwordFieldKey),
      TestData.password,
    );
    await tester.tap(find.byKey(LoginScreen.submitButtonKey));
    await tester.pump();

    verify(
      () => loginBloc.add(
        const LoginSubmittedEvent(
          email: TestData.email,
          password: TestData.password,
        ),
      ),
    ).called(1);
  });

  testWidgets('shows the loading overlay while loading', (tester) async {
    when(() => loginBloc.state).thenReturn(const LoginLoadingState());

    await pumpScreen(tester);

    expect(find.byKey(LoadingOverlay.overlayKey), findsOneWidget);
  });

  testWidgets('shows an error snackbar on failure', (tester) async {
    whenListen(
      loginBloc,
      Stream.fromIterable(const [
        LoginLoadingState(),
        LoginFailureState(ServerFailure(message: 'Invalid credentials')),
      ]),
      initialState: const LoginInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text('Invalid credentials'), findsOneWidget);
  });

  testWidgets('on success tells AuthSessionBloc the user logged in',
      (tester) async {
    whenListen(
      loginBloc,
      Stream.fromIterable(const [LoginSuccessState(TestData.user)]),
      initialState: const LoginInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    verify(
      () => sessionBloc.add(const AuthSessionLoggedInEvent(TestData.user)),
    ).called(1);
    expect(find.text(AppStrings.loginSuccess), findsOneWidget);
  });

  testWidgets('tapping the sign-up link calls onRegisterTap', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pump();

    expect(registerTaps, 1);
  });
}
