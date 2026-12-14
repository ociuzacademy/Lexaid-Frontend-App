import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';

import '../../helpers/mocks.dart';
import '../../helpers/test_data.dart';

void main() {
  late MockDio dio;
  late DioClient client;

  setUp(() {
    dio = MockDio();
    client = DioClient(TestData.config, dio: dio);
  });

  test('get and post forward to Dio', () async {
    when(() => dio.get<dynamic>(any()))
        .thenAnswer((_) async => TestData.response('ok'));
    when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
        .thenAnswer((_) async => TestData.response('created'));

    expect((await client.get('a/')).data, 'ok');
    expect((await client.post('b/', data: {'x': 1})).data, 'created');
    verify(() => dio.post<dynamic>('b/', data: {'x': 1})).called(1);
  });

  test('resolveUrl joins the base URL and a server path', () {
    expect(
      client.resolveUrl('/media/a.jpg'),
      'https://api.example.com/media/a.jpg',
    );
  });

  test('creates its own configured Dio when none is given', () {
    expect(() => DioClient(TestData.config), returnsNormally);
  });
}
