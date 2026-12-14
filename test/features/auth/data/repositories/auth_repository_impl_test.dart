import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';
import 'package:online_complaint_registration/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockAuthRemoteDataSource remote;
  late MockAuthLocalDataSource local;
  late AuthRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(TestData.userModel));

  setUp(() {
    remote = MockAuthRemoteDataSource();
    local = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(remote: remote, local: local);
  });

  group('login', () {
    void stubLogin(Future<UserModel> Function() answer) {
      when(
        () => remote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) => answer());
    }

    test('maps the model to a User entity and caches the session', () async {
      stubLogin(() async => TestData.userModel);
      when(() => local.cacheSession(any())).thenAnswer((_) async {});

      final result = await repository.login(
        email: TestData.email,
        password: TestData.password,
      );

      expect(result, const Ok<User>(TestData.user));
      result.fold((_) => fail('expected Ok'), (user) {
        expect(user.runtimeType, User);
      });
      verify(() => local.cacheSession(TestData.userModel)).called(1);
    });

    final cases = <AppException, Failure>{
      const ServerException(statusCode: 401, message: 'Nope'):
          const ServerFailure(statusCode: 401, message: 'Nope'),
      const NetworkException(): const NetworkFailure(),
      const RequestTimeoutException(): const TimeoutFailure(),
      const ParsingException(): const ParsingFailure(),
    };
    cases.forEach((exception, failure) {
      test(
          '${exception.runtimeType} → ${failure.runtimeType}, '
          'nothing cached', () async {
        stubLogin(() async => throw exception);

        final result = await repository.login(email: 'a', password: 'b');

        expect(result, Err<User>(failure));
        verifyNever(() => local.cacheSession(any()));
      });
    });

    test('a cache error after login becomes CacheFailure', () async {
      stubLogin(() async => TestData.userModel);
      when(() => local.cacheSession(any())).thenThrow(const CacheException());

      final result = await repository.login(email: 'a', password: 'b');

      expect(result, const Err<User>(CacheFailure()));
    });
  });

  group('register', () {
    test('returns Ok when the remote call succeeds', () async {
      when(
        () => remote.register(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.register(
        fullName: TestData.fullName,
        email: TestData.email,
        password: TestData.password,
      );

      expect(result.isOk, isTrue);
      verifyNever(() => local.cacheSession(any()));
    });

    test('maps ServerException to ServerFailure', () async {
      when(
        () => remote.register(
          fullName: any(named: 'fullName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const ServerException(statusCode: 400, message: 'Taken'));

      final result = await repository.register(
        fullName: 'A',
        email: 'b',
        password: 'c',
      );

      expect(
        result,
        const Err<void>(ServerFailure(statusCode: 400, message: 'Taken')),
      );
    });
  });

  group('getCachedSession', () {
    test('returns the cached user as an entity', () async {
      when(() => local.getCachedSession())
          .thenAnswer((_) async => TestData.userModel);

      expect(
        await repository.getCachedSession(),
        const Ok<User?>(TestData.user),
      );
    });

    test('returns Ok(null) when nothing is cached', () async {
      when(() => local.getCachedSession()).thenAnswer((_) async => null);

      expect(await repository.getCachedSession(), const Ok<User?>(null));
    });

    test('maps CacheException to CacheFailure', () async {
      when(() => local.getCachedSession()).thenThrow(const CacheException());

      expect(
        await repository.getCachedSession(),
        const Err<User?>(CacheFailure()),
      );
    });
  });

  test('logout clears the local session', () async {
    when(() => local.clearSession()).thenAnswer((_) async {});

    final result = await repository.logout();

    expect(result.isOk, isTrue);
    verify(() => local.clearSession()).called(1);
  });
}
