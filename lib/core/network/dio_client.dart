import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:online_complaint_registration/core/config/app_config.dart';

/// Thin wrapper around [Dio], configured from [AppConfig].
///
/// Pass a [dio] in tests to replace the real HTTP client with a mock.
class DioClient {
  DioClient(this._config, {Dio? dio}) : _dio = dio ?? _createDio(_config);

  final AppConfig _config;
  final Dio _dio;

  static Dio _createDio(AppConfig config) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.receiveTimeout,
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );
    if (config.enableNetworkLogs && kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          // Request bodies contain passwords, so they are never logged.
          requestBody: false,
          responseBody: true,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }
    return dio;
  }

  Future<Response<dynamic>> get(String path) => _dio.get<dynamic>(path);

  Future<Response<dynamic>> post(String path, {Object? data}) =>
      _dio.post<dynamic>(path, data: data);

  /// Turns a server-relative path such as `/media/a.jpg` into a full URL.
  String resolveUrl(String path) =>
      Uri.parse(_config.baseUrl).resolve(path).toString();
}
