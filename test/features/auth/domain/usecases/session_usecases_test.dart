import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/logout_usecase.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  test('GetCachedSessionUseCase returns what the repository returns', () async {
    when(() => repository.getCachedSession())
        .thenAnswer((_) async => const Ok<User?>(TestData.user));

    final result = await GetCachedSessionUseCase(repository)(const NoParams());

    expect(result, const Ok<User?>(TestData.user));
  });

  test('LogoutUseCase forwards failures from the repository', () async {
    when(() => repository.logout())
        .thenAnswer((_) async => const Err<void>(CacheFailure()));

    final result = await LogoutUseCase(repository)(const NoParams());

    expect(result, const Err<void>(CacheFailure()));
  });
}
