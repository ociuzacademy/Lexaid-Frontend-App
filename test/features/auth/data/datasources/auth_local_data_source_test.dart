import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/storage/storage_keys.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_local_data_source.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockSecureStorageService storage;
  late AuthLocalDataSourceImpl dataSource;

  setUp(() {
    storage = MockSecureStorageService();
    dataSource = AuthLocalDataSourceImpl(storage);
  });

  test('cacheSession writes the user as JSON under the session key', () async {
    when(
      () => storage.write(key: any(named: 'key'), value: any(named: 'value')),
    ).thenAnswer((_) async {});

    await dataSource.cacheSession(TestData.userModel);

    verify(
      () => storage.write(
        key: StorageKeys.session,
        value: jsonEncode(TestData.userModel.toJson()),
      ),
    ).called(1);
  });

  test('getCachedSession returns the saved user', () async {
    when(() => storage.read(key: StorageKeys.session))
        .thenAnswer((_) async => jsonEncode(TestData.userModel.toJson()));

    expect(await dataSource.getCachedSession(), TestData.userModel);
  });

  test('getCachedSession returns null when nothing is saved', () async {
    when(() => storage.read(key: StorageKeys.session))
        .thenAnswer((_) async => null);

    expect(await dataSource.getCachedSession(), isNull);
  });

  test('getCachedSession throws CacheException for corrupted data', () {
    when(() => storage.read(key: StorageKeys.session))
        .thenAnswer((_) async => '{broken');

    expect(dataSource.getCachedSession, throwsA(const CacheException()));
  });

  test('clearSession deletes the session key', () async {
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

    await dataSource.clearSession();

    verify(() => storage.delete(key: StorageKeys.session)).called(1);
  });
}
