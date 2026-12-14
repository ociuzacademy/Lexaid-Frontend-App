import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/login_usecase.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockAuthRepository repository;
  late LoginUseCase useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = LoginUseCase(repository);
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Ok(TestData.user));
  });

  test('trims and lower-cases the email, keeps the password as typed',
      () async {
    final result = await useCase(
      const LoginParams(email: '  Citizen@Example.COM ', password: ' pw '),
    );

    expect(result, const Ok<User>(TestData.user));
    verify(
      () => repository.login(email: 'citizen@example.com', password: ' pw '),
    ).called(1);
  });
}
