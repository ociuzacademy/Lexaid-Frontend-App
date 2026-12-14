import 'package:dio/dio.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/dio_exception_mapper.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';

/// Talks to the auth API. Throws [AppException]s, never returns errors.
abstract interface class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _send(
      () => _client.post(
        JsonUrl.userLogin,
        data: {
          'id': 0,
          'email': email,
          'password': password,
          'role': UserModel.defaultRole,
        },
      ),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) throw const ParsingException();
    try {
      return UserModel.fromLoginJson(body);
    } on TypeError {
      throw const ParsingException();
    }
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _send(
      () => _client.post(
        JsonUrl.userSignUp,
        data: {
          'id': 0,
          'fullname': fullName,
          'password': password,
          'email': email,
          'role': UserModel.defaultRole,
        },
      ),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) throw const ParsingException();
    // The API answers 200 with only a "message" when the user was NOT created.
    if (!body.containsKey('data')) {
      throw ServerException(
        statusCode: response.statusCode,
        message: DioExceptionMapper.extractMessage(body),
      );
    }
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw DioExceptionMapper.map(exception);
    }
  }
}
