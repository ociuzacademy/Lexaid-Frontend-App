import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/register_usecase.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late RegisterUseCase useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = RegisterUseCase(repository);
    when(
      () => repository.register(
        fullName: any(named: 'fullName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Ok<void>(null));
  });

  test('normalises name and email before registering', () async {
    await useCase(
      const RegisterParams(
        fullName: '  Asha    Kumar ',
        email: ' ASHA@Mail.com ',
        password: 'Pass word',
      ),
    );

    verify(
      () => repository.register(
        fullName: 'Asha Kumar',
        email: 'asha@mail.com',
        password: 'Pass word',
      ),
    ).called(1);
  });
}
