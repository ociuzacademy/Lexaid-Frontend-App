import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockDio dio;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDio();
    dataSource = AuthRemoteDataSourceImpl(
      DioClient(TestData.config, dio: dio),
    );
  });

  void stubPost(Future<Response<dynamic>> Function() answer) {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenAnswer((_) => answer());
  }

  group('login', () {
    test('posts the credentials and returns the parsed user', () async {
      stubPost(() async => TestData.response(TestData.loginJson));

      final user = await dataSource.login(
        email: TestData.email,
        password: TestData.password,
      );

      expect(user, TestData.userModel);
      verify(
        () => dio.post<dynamic>(
          JsonUrl.userLogin,
          data: {
            'id': 0,
            'email': TestData.email,
            'password': TestData.password,
            'role': 'user',
          },
        ),
      ).called(1);
    });

    test('4xx with an API message throws ServerException with it', () {
      stubPost(
        () async =>
            throw TestData.badResponse(401, {'message': 'Invalid credentials'}),
      );

      expect(
        () => dataSource.login(email: 'a@b.co', password: 'x'),
        throwsA(
          const ServerException(
            statusCode: 401,
            message: 'Invalid credentials',
          ),
        ),
      );
    });

    test('offline throws NetworkException', () {
      stubPost(() async => throw TestData.offline());

      expect(
        () => dataSource.login(email: 'a@b.co', password: 'x'),
        throwsA(const NetworkException()),
      );
    });

    test('timeout throws RequestTimeoutException', () {
      stubPost(() async => throw TestData.timeout());

      expect(
        () => dataSource.login(email: 'a@b.co', password: 'x'),
        throwsA(const RequestTimeoutException()),
      );
    });

    test('malformed JSON throws ParsingException', () {
      stubPost(() async => TestData.response('<html>not json</html>'));

      expect(
        () => dataSource.login(email: 'a@b.co', password: 'x'),
        throwsA(const ParsingException()),
      );
    });

    test('JSON with wrong field types throws ParsingException', () {
      stubPost(() async => TestData.response({'id': 'seven'}));

      expect(
        () => dataSource.login(email: 'a@b.co', password: 'x'),
        throwsA(const ParsingException()),
      );
    });
  });

  group('register', () {
    test('posts the new user and completes when "data" is present', () async {
      stubPost(() async => TestData.response(TestData.registerJson));

      await dataSource.register(
        fullName: TestData.fullName,
        email: TestData.email,
        password: TestData.password,
      );

      verify(
        () => dio.post<dynamic>(
          JsonUrl.userSignUp,
          data: {
            'id': 0,
            'fullname': TestData.fullName,
            'password': TestData.password,
            'email': TestData.email,
            'role': 'user',
          },
        ),
      ).called(1);
    });

    test('200 without "data" throws ServerException with the message', () {
      stubPost(
        () async => TestData.response({'message': 'Email already exists'}),
      );

      expect(
        () => dataSource.register(
          fullName: TestData.fullName,
          email: TestData.email,
          password: TestData.password,
        ),
        throwsA(
          const ServerException(
            statusCode: 200,
            message: 'Email already exists',
          ),
        ),
      );
    });

    test('400 with Django field errors throws ServerException', () {
      stubPost(
        () async => throw TestData.badResponse(400, {
          'email': ['user with this email already exists.'],
        }),
      );

      expect(
        () => dataSource.register(
          fullName: TestData.fullName,
          email: TestData.email,
          password: TestData.password,
        ),
        throwsA(
          const ServerException(
            statusCode: 400,
            message: 'user with this email already exists.',
          ),
        ),
      );
    });
  });
}
