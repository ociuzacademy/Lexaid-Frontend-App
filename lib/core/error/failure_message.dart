import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';

/// Converts a [Failure] into text for the user. Presentation-only helper.
///
/// [ValidationFailure] is feature-specific, so screens handle it themselves
/// and only fall back to this.
extension FailureMessage on Failure {
  String toDisplayMessage() => switch (this) {
        ServerFailure(:final message?) when message.isNotEmpty => message,
        ServerFailure() => AppStrings.serverError,
        NetworkFailure() => AppStrings.networkError,
        TimeoutFailure() => AppStrings.timeoutError,
        CacheFailure() => AppStrings.cacheError,
        ParsingFailure() => AppStrings.badResponse,
        LocationFailure(issue: LocationIssue.serviceDisabled) =>
          AppStrings.locationServiceDisabled,
        LocationFailure(issue: LocationIssue.permissionDenied) =>
          AppStrings.locationPermissionDenied,
        LocationFailure(issue: LocationIssue.permissionDeniedForever) =>
          AppStrings.locationPermissionDeniedForever,
        LocationFailure(issue: LocationIssue.unavailable) =>
          AppStrings.locationUnavailable,
        DeviceFailure(feature: DeviceFeature.imagePicker) =>
          AppStrings.imagePickFailed,
        DeviceFailure(feature: DeviceFeature.speech) =>
          AppStrings.speechUnavailable,
        ValidationFailure() => AppStrings.unexpectedError,
        UnexpectedFailure() => AppStrings.unexpectedError,
      };
}
