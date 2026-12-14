import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';

/// Generic encrypted key/value storage. Platform errors become
/// [CacheException], so callers only deal with our own exception types.
class SecureStorageService {
  const SecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  Future<void> write({required String key, required String value}) async {
    try {
      await _storage.write(key: key, value: value);
    } on Object {
      throw const CacheException();
    }
  }

  Future<String?> read({required String key}) async {
    try {
      return await _storage.read(key: key);
    } on Object {
      throw const CacheException();
    }
  }

  Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
    } on Object {
      throw const CacheException();
    }
  }
}
