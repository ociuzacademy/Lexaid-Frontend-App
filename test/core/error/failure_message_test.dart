import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/error/failures.dart';

enum _Reason { any }

void main() {
  group('FailureMessage', () {
    test('uses the API message when the server sent one', () {
      const failure = ServerFailure(statusCode: 401, message: 'Wrong password');

      expect(failure.toDisplayMessage(), 'Wrong password');
    });

    test('falls back to generic texts from AppStrings', () {
      expect(const ServerFailure().toDisplayMessage(), AppStrings.serverError);
      expect(
        const NetworkFailure().toDisplayMessage(),
        AppStrings.networkError,
      );
      expect(
        const TimeoutFailure().toDisplayMessage(),
        AppStrings.timeoutError,
      );
      expect(const CacheFailure().toDisplayMessage(), AppStrings.cacheError);
      expect(
        const ParsingFailure().toDisplayMessage(),
        AppStrings.badResponse,
      );
      expect(
        const LocationFailure(LocationIssue.serviceDisabled).toDisplayMessage(),
        AppStrings.locationServiceDisabled,
      );
      expect(
        const DeviceFailure(DeviceFeature.speech).toDisplayMessage(),
        AppStrings.speechUnavailable,
      );
      expect(
        const ValidationFailure(_Reason.any).toDisplayMessage(),
        AppStrings.unexpectedError,
      );
      expect(
        const UnexpectedFailure().toDisplayMessage(),
        AppStrings.unexpectedError,
      );
    });
  });
}
