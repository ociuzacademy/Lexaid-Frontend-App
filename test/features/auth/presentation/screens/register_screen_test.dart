import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/screens/register_screen.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockRegisterBloc bloc;
  var registeredCalls = 0;

  setUpAll(
    () => registerFallbackValue(
      const RegisterSubmittedEvent(fullName: '', email: '', password: ''),
    ),
  );

  setUp(() {
    bloc = MockRegisterBloc();
    registeredCalls = 0;
    when(() => bloc.state).thenReturn(const RegisterInitialState());
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpApp(
        BlocProvider<RegisterBloc>.value(
          value: bloc,
          child: RegisterScreen(
            onRegistered: () => registeredCalls++,
            onLoginTap: () {},
          ),
        ),
      );

  testWidgets('shows validation errors for invalid input', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byKey(RegisterScreen.nameFieldKey), 'Al');
    await tester.enterText(find.byKey(RegisterScreen.emailFieldKey), 'bad');
    await tester.tap(find.byKey(RegisterScreen.submitButtonKey));
    await tester.pump();

    expect(find.text(AppStrings.nameTooShort), findsOneWidget);
    expect(find.text(AppStrings.emailInvalid), findsOneWidget);
    expect(find.text(AppStrings.passwordRequired), findsOneWidget);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('valid submit dispatches RegisterSubmittedEvent', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(
      find.byKey(RegisterScreen.nameFieldKey),
      TestData.fullName,
    );
    await tester.enterText(
      find.byKey(RegisterScreen.emailFieldKey),
      TestData.email,
    );
    await tester.enterText(
      find.byKey(RegisterScreen.passwordFieldKey),
      TestData.password,
    );
    await tester.tap(find.byKey(RegisterScreen.submitButtonKey));
    await tester.pump();

    verify(
      () => bloc.add(
        const RegisterSubmittedEvent(
          fullName: TestData.fullName,
          email: TestData.email,
          password: TestData.password,
        ),
      ),
    ).called(1);
  });

  testWidgets('shows the loading overlay while loading', (tester) async {
    when(() => bloc.state).thenReturn(const RegisterLoadingState());

    await pumpScreen(tester);

    expect(find.byKey(LoadingOverlay.overlayKey), findsOneWidget);
  });

  testWidgets('shows an error snackbar on failure', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        RegisterFailureState(ServerFailure(message: 'Email taken')),
      ]),
      initialState: const RegisterInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text('Email taken'), findsOneWidget);
    expect(registeredCalls, 0);
  });

  testWidgets('on success shows a message and calls onRegistered',
      (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [RegisterSuccessState()]),
      initialState: const RegisterInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.registerSuccess), findsOneWidget);
    expect(registeredCalls, 1);
  });
}
