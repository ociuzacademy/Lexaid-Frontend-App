import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/feedback/data/datasources/feedback_remote_data_source.dart';
import 'package:online_complaint_registration/features/feedback/data/models/feedback_request_model.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockDio dio;
  late FeedbackRemoteDataSourceImpl dataSource;

  const request = FeedbackRequestModel(userId: 7, rating: 4.5, message: 'Good');

  setUp(() {
    dio = MockDio();
    dataSource =
        FeedbackRemoteDataSourceImpl(DioClient(TestData.config, dio: dio));
  });

  test('posts user, rate and feedback', () async {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => TestData.response({}, statusCode: 201));

    await dataSource.submitFeedback(request);

    verify(
      () => dio.post<dynamic>(
        JsonUrl.userFeedback,
        data: {'user': 7, 'rate': 4.5, 'feedback': 'Good'},
      ),
    ).called(1);
  });

  test('4xx with an API message throws ServerException', () {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenThrow(TestData.badResponse(400, {'detail': 'Invalid user'}));

    expect(
      () => dataSource.submitFeedback(request),
      throwsA(
        const ServerException(statusCode: 400, message: 'Invalid user'),
      ),
    );
  });

  test('offline throws NetworkException', () {
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenThrow(TestData.offline());

    expect(
      () => dataSource.submitFeedback(request),
      throwsA(const NetworkException()),
    );
  });

  test('the mock data source always succeeds', () async {
    await const FeedbackMockDataSource(delay: Duration.zero)
        .submitFeedback(request);
  });
}
