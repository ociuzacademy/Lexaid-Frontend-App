import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_mock_data_source.dart';

void main() {
  const dataSource = AuthMockDataSource(delay: Duration.zero);

  test('login succeeds for any password except the wrong one', () async {
    final user = await dataSource.login(email: 'asha@x.com', password: 'ok');

    expect(user.id, AuthMockDataSource.mockUserId);
    expect(user.email, 'asha@x.com');
    expect(user.fullName, 'asha');
  });

  test('login with the wrong password throws a 401', () {
    expect(
      () => dataSource.login(
        email: 'asha@x.com',
        password: AuthMockDataSource.wrongPassword,
      ),
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'code', 401)),
    );
  });

  test('register fails for the taken email only', () async {
    await dataSource.register(fullName: 'A', email: 'new@x.com', password: 'p');

    expect(
      () => dataSource.register(
        fullName: 'A',
        email: AuthMockDataSource.takenEmail,
        password: 'p',
      ),
      throwsA(isA<ServerException>()),
    );
  });
}
