import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/error/failures.dart';

/// Exceptions are THROWN by data sources only. Repositories catch them with
/// `guard()` and turn them into [Failure]s.
sealed class AppException extends Equatable implements Exception {
  const AppException();

  @override
  List<Object?> get props => [];
}

final class ServerException extends AppException {
  const ServerException({this.statusCode, this.message});

  final int? statusCode;
  final String? message;

  @override
  List<Object?> get props => [statusCode, message];
}

final class NetworkException extends AppException {
  const NetworkException();
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException();
}

final class CacheException extends AppException {
  const CacheException();
}

/// The server answered, but the body was not what we expected.
final class ParsingException extends AppException {
  const ParsingException();
}

final class LocationException extends AppException {
  const LocationException(this.issue);

  final LocationIssue issue;

  @override
  List<Object?> get props => [issue];
}

final class DeviceException extends AppException {
  const DeviceException(this.feature);

  final DeviceFeature feature;

  @override
  List<Object?> get props => [feature];
}
