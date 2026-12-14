import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/error/error_handler.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';

void main() {
  group('guard', () {
    test('returns Ok with the value when the action succeeds', () async {
      final result = await guard(() async => 'done');

      expect(result, const Ok('done'));
    });

    final cases = <AppException, Failure>{
      const ServerException(statusCode: 400, message: 'Bad'):
          const ServerFailure(statusCode: 400, message: 'Bad'),
      const NetworkException(): const NetworkFailure(),
      const RequestTimeoutException(): const TimeoutFailure(),
      const CacheException(): const CacheFailure(),
      const ParsingException(): const ParsingFailure(),
      const LocationException(LocationIssue.permissionDenied):
          const LocationFailure(LocationIssue.permissionDenied),
      const DeviceException(DeviceFeature.speech):
          const DeviceFailure(DeviceFeature.speech),
    };

    cases.forEach((exception, failure) {
      test('maps ${exception.runtimeType} to ${failure.runtimeType}', () async {
        final result = await guard<void>(() async => throw exception);

        expect(result, Err<void>(failure));
      });
    });

    test('maps any other error to UnexpectedFailure (never throws)', () async {
      final result = await guard<void>(() async => throw StateError('boom'));

      expect(result, const Err<void>(UnexpectedFailure()));
    });
  });
}
