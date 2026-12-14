import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_category_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockDio dio;
  late GrievanceRemoteDataSourceImpl dataSource;

  setUp(() {
    dio = MockDio();
    dataSource =
        GrievanceRemoteDataSourceImpl(DioClient(TestData.config, dio: dio));
  });

  group('getCategories', () {
    test('parses the list', () async {
      when(() => dio.get<dynamic>(any()))
          .thenAnswer((_) async => TestData.response(TestData.categoriesJson));

      final result = await dataSource.getCategories();

      expect(result, const [
        ComplaintCategoryModel(id: 2, name: 'Water Leakage'),
        ComplaintCategoryModel(id: 1, name: 'Garbage'),
      ]);
      verify(() => dio.get<dynamic>(JsonUrl.complaintCategories)).called(1);
    });

    test('malformed JSON throws ParsingException', () {
      when(() => dio.get<dynamic>(any()))
          .thenAnswer((_) async => TestData.response({'not': 'a list'}));

      expect(dataSource.getCategories, throwsA(const ParsingException()));
    });

    test('wrong item types throw ParsingException', () {
      when(() => dio.get<dynamic>(any())).thenAnswer(
        (_) async => TestData.response([
          {'id': 'one', 'name': 1},
        ]),
      );

      expect(dataSource.getCategories, throwsA(const ParsingException()));
    });

    test('offline throws NetworkException', () {
      when(() => dio.get<dynamic>(any())).thenThrow(TestData.offline());

      expect(dataSource.getCategories, throwsA(const NetworkException()));
    });

    test('500 throws ServerException', () {
      when(() => dio.get<dynamic>(any()))
          .thenThrow(TestData.badResponse(500, '<html>error</html>'));

      expect(
        dataSource.getCategories,
        throwsA(const ServerException(statusCode: 500)),
      );
    });
  });

  group('getUserComplaints', () {
    test('calls the user endpoint and resolves media URLs', () async {
      when(() => dio.get<dynamic>(any())).thenAnswer(
        (_) async => TestData.response([TestData.complaintJson]),
      );

      final result = await dataSource.getUserComplaints(7);

      expect(result.single.toEntity(), TestData.complaint);
      verify(() => dio.get<dynamic>(JsonUrl.userComplaints(7))).called(1);
    });
  });

  group('submitComplaint', () {
    late Directory tempDir;

    setUp(() => tempDir = Directory.systemTemp.createTempSync('grievance'));
    tearDown(() => tempDir.deleteSync(recursive: true));

    NewComplaintModel modelWithFiles({bool createFiles = true}) {
      final evidence = File('${tempDir.path}/evidence.jpg');
      final aadhaar = File('${tempDir.path}/aadhaar.jpg');
      if (createFiles) {
        evidence.writeAsBytesSync([1, 2, 3]);
        aadhaar.writeAsBytesSync([4, 5, 6]);
      }
      final base = TestData.newComplaint;
      return NewComplaintModel.fromEntity(
        NewComplaint(
          userId: base.userId,
          name: base.name,
          email: base.email,
          phone: base.phone,
          address: base.address,
          city: base.city,
          categoryId: base.categoryId,
          description: base.description,
          dateOfIncident: base.dateOfIncident,
          location: base.location,
          evidencePath: evidence.path,
          aadhaarPhotoPath: aadhaar.path,
        ),
      );
    }

    test('posts multipart data with both photos', () async {
      when(() => dio.post<dynamic>(any(), data: any(named: 'data')))
          .thenAnswer((_) async => TestData.response({}, statusCode: 201));

      await dataSource.submitComplaint(modelWithFiles());

      final captured = verify(
        () => dio.post<dynamic>(
          JsonUrl.complaintRegister,
          data: captureAny(named: 'data'),
        ),
      ).captured.single as FormData;
      expect(
        captured.files.map((file) => file.key),
        containsAll(['photo', 'aadhaar_photo']),
      );
      expect(
        Map.fromEntries(captured.fields)['date_of_incident'],
        '2026-11-01',
      );
    });

    test('missing photo files throw DeviceException (nothing is sent)', () {
      expect(
        () => dataSource.submitComplaint(modelWithFiles(createFiles: false)),
        throwsA(const DeviceException(DeviceFeature.imagePicker)),
      );
      verifyNever(() => dio.post<dynamic>(any(), data: any(named: 'data')));
    });

    test('400 with an API message throws ServerException', () {
      when(() => dio.post<dynamic>(any(), data: any(named: 'data'))).thenThrow(
        TestData.badResponse(400, {
          'phone': ['Enter a valid phone number.'],
        }),
      );

      expect(
        () => dataSource.submitComplaint(modelWithFiles()),
        throwsA(
          const ServerException(
            statusCode: 400,
            message: 'Enter a valid phone number.',
          ),
        ),
      );
    });
  });
}
