import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/login_usecase.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockLoginUseCase login;

  setUpAll(
    () => registerFallbackValue(const LoginParams(email: '', password: '')),
  );

  setUp(() => login = MockLoginUseCase());

  const event = LoginSubmittedEvent(
    email: TestData.email,
    password: TestData.password,
  );

  test('initial state is LoginInitialState', () {
    expect(LoginBloc(login: login).state, const LoginInitialState());
  });

  blocTest<LoginBloc, LoginState>(
    'emits [Loading, Success] when login succeeds',
    setUp: () => when(() => login(any()))
        .thenAnswer((_) async => const Ok<User>(TestData.user)),
    build: () => LoginBloc(login: login),
    act: (bloc) => bloc.add(event),
    expect: () => const [
      LoginLoadingState(),
      LoginSuccessState(TestData.user),
    ],
    verify: (_) => verify(
      () => login(
        const LoginParams(email: TestData.email, password: TestData.password),
      ),
    ).called(1),
  );

  blocTest<LoginBloc, LoginState>(
    'emits [Loading, Failure] when login fails',
    setUp: () => when(() => login(any()))
        .thenAnswer((_) async => const Err<User>(NetworkFailure())),
    build: () => LoginBloc(login: login),
    act: (bloc) => bloc.add(event),
    expect: () => const [
      LoginLoadingState(),
      LoginFailureState(NetworkFailure()),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'ignores a second submit while the first is loading',
    setUp: () => when(() => login(any())).thenAnswer(
      (_) => Future.delayed(
        const Duration(milliseconds: 50),
        () => const Ok<User>(TestData.user),
      ),
    ),
    build: () => LoginBloc(login: login),
    act: (bloc) => bloc
      ..add(event)
      ..add(event),
    wait: const Duration(milliseconds: 100),
    expect: () => const [
      LoginLoadingState(),
      LoginSuccessState(TestData.user),
    ],
    verify: (_) => verify(() => login(any())).called(1),
  );
}
