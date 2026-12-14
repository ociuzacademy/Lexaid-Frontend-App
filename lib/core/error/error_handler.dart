import 'dart:developer' as developer;

import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';

/// Runs [action] and converts every outcome into a [Result].
///
/// Repositories wrap each method body in `guard`, so they never throw.
Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Ok<T>(await action());
  } on AppException catch (exception) {
    return Err<T>(mapExceptionToFailure(exception));
  } on Object catch (error, stackTrace) {
    developer.log(
      'Unexpected error inside guard()',
      name: 'guard',
      error: error,
      stackTrace: stackTrace,
    );
    return Err<T>(const UnexpectedFailure());
  }
}

Failure mapExceptionToFailure(AppException exception) => switch (exception) {
      ServerException(:final statusCode, :final message) =>
        ServerFailure(statusCode: statusCode, message: message),
      NetworkException() => const NetworkFailure(),
      RequestTimeoutException() => const TimeoutFailure(),
      CacheException() => const CacheFailure(),
      ParsingException() => const ParsingFailure(),
      LocationException(:final issue) => LocationFailure(issue),
      DeviceException(:final feature) => DeviceFailure(feature),
    };
