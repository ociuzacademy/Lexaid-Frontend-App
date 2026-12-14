import 'package:dio/dio.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/dio_exception_mapper.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/feedback/data/models/feedback_request_model.dart';

abstract interface class FeedbackRemoteDataSource {
  Future<void> submitFeedback(FeedbackRequestModel request);
}

class FeedbackRemoteDataSourceImpl implements FeedbackRemoteDataSource {
  const FeedbackRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<void> submitFeedback(FeedbackRequestModel request) async {
    try {
      await _client.post(JsonUrl.userFeedback, data: request.toJson());
    } on DioException catch (exception) {
      throw DioExceptionMapper.map(exception);
    }
  }
}

/// Fake backend used when `AppConfig.useMockData` is true.
class FeedbackMockDataSource implements FeedbackRemoteDataSource {
  const FeedbackMockDataSource({
    this.delay = const Duration(milliseconds: 600),
  });

  final Duration delay;

  @override
  Future<void> submitFeedback(FeedbackRequestModel request) =>
      Future<void>.delayed(delay);
}
