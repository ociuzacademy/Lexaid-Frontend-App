import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/storage/secure_storage_service.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockFlutterSecureStorage storage;
  late SecureStorageService service;

  setUp(() {
    storage = MockFlutterSecureStorage();
    service = SecureStorageService(storage);
  });

  test('write, read and delete forward to FlutterSecureStorage', () async {
    when(
      () => storage.write(key: any(named: 'key'), value: any(named: 'value')),
    ).thenAnswer((_) async {});
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((_) async => 'value');
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});

    await service.write(key: 'k', value: 'value');
    expect(await service.read(key: 'k'), 'value');
    await service.delete(key: 'k');

    verify(() => storage.write(key: 'k', value: 'value')).called(1);
    verify(() => storage.delete(key: 'k')).called(1);
  });

  test('platform errors become CacheException', () async {
    when(() => storage.read(key: any(named: 'key')))
        .thenThrow(Exception('keystore broken'));

    expect(
      () => service.read(key: 'k'),
      throwsA(const CacheException()),
    );
  });
}
