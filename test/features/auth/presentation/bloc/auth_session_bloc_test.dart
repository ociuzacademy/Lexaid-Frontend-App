import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGetCachedSessionUseCase getCachedSession;
  late MockLogoutUseCase logout;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getCachedSession = MockGetCachedSessionUseCase();
    logout = MockLogoutUseCase();
  });

  AuthSessionBloc build() =>
      AuthSessionBloc(getCachedSession: getCachedSession, logout: logout);

  test('initial state is Unknown', () {
    expect(build().state, const AuthSessionUnknownState());
  });

  blocTest<AuthSessionBloc, AuthSessionState>(
    'Started with a cached user → Authenticated',
    setUp: () => when(() => getCachedSession(any()))
        .thenAnswer((_) async => const Ok<User?>(TestData.user)),
    build: build,
    act: (bloc) => bloc.add(const AuthSessionStartedEvent()),
    expect: () => const [AuthSessionAuthenticatedState(TestData.user)],
  );

  blocTest<AuthSessionBloc, AuthSessionState>(
    'Started without a cached user → Unauthenticated',
    setUp: () => when(() => getCachedSession(any()))
        .thenAnswer((_) async => const Ok<User?>(null)),
    build: build,
    act: (bloc) => bloc.add(const AuthSessionStartedEvent()),
    expect: () => const [AuthSessionUnauthenticatedState()],
  );

  blocTest<AuthSessionBloc, AuthSessionState>(
    'Started with a storage failure → Unauthenticated',
    setUp: () => when(() => getCachedSession(any()))
        .thenAnswer((_) async => const Err<User?>(CacheFailure())),
    build: build,
    act: (bloc) => bloc.add(const AuthSessionStartedEvent()),
    expect: () => const [AuthSessionUnauthenticatedState()],
  );

  blocTest<AuthSessionBloc, AuthSessionState>(
    'rememberLogin off: Started forgets the saved user, so Unauthenticated',
    setUp: () =>
        when(() => logout(any())).thenAnswer((_) async => const Ok<void>(null)),
    build: () => AuthSessionBloc(
      getCachedSession: getCachedSession,
      logout: logout,
      rememberLogin: false,
    ),
    act: (bloc) => bloc.add(const AuthSessionStartedEvent()),
    expect: () => const [AuthSessionUnauthenticatedState()],
    verify: (_) {
      verify(() => logout(const NoParams())).called(1);
      verifyNever(() => getCachedSession(any()));
    },
  );

  blocTest<AuthSessionBloc, AuthSessionState>(
    'LoggedIn → Authenticated with that user',
    build: build,
    act: (bloc) => bloc.add(const AuthSessionLoggedInEvent(TestData.user)),
    expect: () => const [AuthSessionAuthenticatedState(TestData.user)],
  );

  blocTest<AuthSessionBloc, AuthSessionState>(
    'LogoutRequested clears storage → Unauthenticated (even if it fails)',
    setUp: () => when(() => logout(any()))
        .thenAnswer((_) async => const Err<void>(CacheFailure())),
    build: build,
    seed: () => const AuthSessionAuthenticatedState(TestData.user),
    act: (bloc) => bloc.add(const AuthSessionLogoutRequestedEvent()),
    expect: () => const [AuthSessionUnauthenticatedState()],
    verify: (_) => verify(() => logout(const NoParams())).called(1),
  );
}
