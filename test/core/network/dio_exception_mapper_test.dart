import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/network/dio_exception_mapper.dart';

import '../../helpers/test_data.dart';

DioException _exception(DioExceptionType type, {Object? error}) => DioException(
      requestOptions: TestData.requestOptions(),
      type: type,
      error: error,
    );

void main() {
  group('DioExceptionMapper.map', () {
    test('timeouts become RequestTimeoutException', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          DioExceptionMapper.map(_exception(type)),
          const RequestTimeoutException(),
        );
      }
    });

    test('connection errors become NetworkException', () {
      expect(
        DioExceptionMapper.map(_exception(DioExceptionType.connectionError)),
        const NetworkException(),
      );
    });

    test('bad responses keep the status code and the API message', () {
      final exception = TestData.badResponse(400, {
        'message': 'Email already used',
      });

      expect(
        DioExceptionMapper.map(exception),
        const ServerException(statusCode: 400, message: 'Email already used'),
      );
    });

    test('unknown error with FormatException becomes ParsingException', () {
      expect(
        DioExceptionMapper.map(
          _exception(
            DioExceptionType.unknown,
            error: const FormatException('bad json'),
          ),
        ),
        const ParsingException(),
      );
    });

    test('unknown error without response becomes NetworkException', () {
      expect(
        DioExceptionMapper.map(_exception(DioExceptionType.unknown)),
        const NetworkException(),
      );
    });
  });

  group('DioExceptionMapper.extractMessage', () {
    test('reads message, detail and Django field errors', () {
      expect(DioExceptionMapper.extractMessage({'message': 'A'}), 'A');
      expect(DioExceptionMapper.extractMessage({'detail': 'B'}), 'B');
      expect(
        DioExceptionMapper.extractMessage({
          'email': ['user with this email already exists.'],
        }),
        'user with this email already exists.',
      );
    });

    test('ignores HTML pages and empty bodies', () {
      expect(DioExceptionMapper.extractMessage('<html>500</html>'), isNull);
      expect(DioExceptionMapper.extractMessage(''), isNull);
      expect(DioExceptionMapper.extractMessage(null), isNull);
    });
  });
}
