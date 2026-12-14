import 'package:equatable/equatable.dart';

/// Why reading the device location failed.
enum LocationIssue {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
}

/// Which device feature failed.
enum DeviceFeature { imagePicker, speech }

/// A failure is an *expected* problem, returned (never thrown) inside
/// `Err(...)`. Blocs turn it into a message for the user.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];
}

final class ServerFailure extends Failure {
  const ServerFailure({this.statusCode, this.message});

  final int? statusCode;

  /// Message sent by the API, if any.
  final String? message;

  @override
  List<Object?> get props => [statusCode, message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

final class CacheFailure extends Failure {
  const CacheFailure();
}

final class ParsingFailure extends Failure {
  const ParsingFailure();
}

final class LocationFailure extends Failure {
  const LocationFailure(this.issue);

  final LocationIssue issue;

  @override
  List<Object?> get props => [issue];
}

final class DeviceFailure extends Failure {
  const DeviceFailure(this.feature);

  final DeviceFeature feature;

  @override
  List<Object?> get props => [feature];
}

/// A business rule was broken. Each feature defines its own enum of reasons
/// and its screen turns the reason into text.
final class ValidationFailure extends Failure {
  const ValidationFailure(this.reason);

  final Enum reason;

  @override
  List<Object?> get props => [reason];
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
