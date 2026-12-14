import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/register_usecase.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockRegisterUseCase register;

  setUpAll(
    () => registerFallbackValue(
      const RegisterParams(fullName: '', email: '', password: ''),
    ),
  );

  setUp(() => register = MockRegisterUseCase());

  const event = RegisterSubmittedEvent(
    fullName: TestData.fullName,
    email: TestData.email,
    password: TestData.password,
  );

  test('initial state is RegisterInitialState', () {
    expect(
      RegisterBloc(register: register).state,
      const RegisterInitialState(),
    );
  });

  blocTest<RegisterBloc, RegisterState>(
    'emits [Loading, Success] when registration succeeds',
    setUp: () => when(() => register(any()))
        .thenAnswer((_) async => const Ok<void>(null)),
    build: () => RegisterBloc(register: register),
    act: (bloc) => bloc.add(event),
    expect: () => const [RegisterLoadingState(), RegisterSuccessState()],
  );

  blocTest<RegisterBloc, RegisterState>(
    'emits [Loading, Failure] when registration fails',
    setUp: () => when(() => register(any())).thenAnswer(
      (_) async => const Err<void>(ServerFailure(message: 'Taken')),
    ),
    build: () => RegisterBloc(register: register),
    act: (bloc) => bloc.add(event),
    expect: () => const [
      RegisterLoadingState(),
      RegisterFailureState(ServerFailure(message: 'Taken')),
    ],
  );

  blocTest<RegisterBloc, RegisterState>(
    'ignores a second submit while loading',
    setUp: () => when(() => register(any())).thenAnswer(
      (_) => Future.delayed(
        const Duration(milliseconds: 50),
        () => const Ok<void>(null),
      ),
    ),
    build: () => RegisterBloc(register: register),
    act: (bloc) => bloc
      ..add(event)
      ..add(event),
    wait: const Duration(milliseconds: 100),
    expect: () => const [RegisterLoadingState(), RegisterSuccessState()],
    verify: (_) => verify(() => register(any())).called(1),
  );
}
