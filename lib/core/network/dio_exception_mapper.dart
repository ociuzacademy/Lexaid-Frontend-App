import 'package:dio/dio.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';

/// The ONLY place where a [DioException] becomes an [AppException].
/// Used inside remote data sources.
abstract final class DioExceptionMapper {
  static const int _maxPlainTextLength = 200;
  static const List<String> _messageKeys = ['message', 'detail', 'error'];

  static AppException map(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        const RequestTimeoutException(),
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate =>
        const NetworkException(),
      DioExceptionType.badResponse => ServerException(
          statusCode: exception.response?.statusCode,
          message: extractMessage(exception.response?.data),
        ),
      DioExceptionType.cancel => ServerException(
          statusCode: exception.response?.statusCode,
        ),
      DioExceptionType.unknown => _mapUnknown(exception),
    };
  }

  static AppException _mapUnknown(DioException exception) {
    if (exception.error is FormatException) return const ParsingException();
    final response = exception.response;
    if (response != null) {
      return ServerException(statusCode: response.statusCode);
    }
    return const NetworkException();
  }

  /// Reads a human message from typical API error bodies:
  /// `{"message": "..."}`, `{"detail": "..."}` or `{"email": ["..."]}`.
  static String? extractMessage(Object? data) {
    if (data is Map) {
      for (final key in _messageKeys) {
        final text = _firstText(data[key]);
        if (text != null) return text;
      }
      for (final value in data.values) {
        final text = _firstText(value);
        if (text != null) return text;
      }
      return null;
    }
    if (data is String) {
      final trimmed = data.trim();
      final looksLikeHtml = trimmed.startsWith('<');
      if (trimmed.isNotEmpty &&
          !looksLikeHtml &&
          trimmed.length <= _maxPlainTextLength) {
        return trimmed;
      }
    }
    return null;
  }

  static String? _firstText(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is List && value.isNotEmpty) return _firstText(value.first);
    return null;
  }
}
