import 'dart:convert';

import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/storage/secure_storage_service.dart';
import 'package:online_complaint_registration/core/storage/storage_keys.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';

/// Saves the logged-in user on the device (encrypted).
abstract interface class AuthLocalDataSource {
  Future<void> cacheSession(UserModel user);

  Future<UserModel?> getCachedSession();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final SecureStorageService _storage;

  @override
  Future<void> cacheSession(UserModel user) => _storage.write(
        key: StorageKeys.session,
        value: jsonEncode(user.toJson()),
      );

  @override
  Future<UserModel?> getCachedSession() async {
    final raw = await _storage.read(key: StorageKeys.session);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) throw const CacheException();
      return UserModel.fromJson(decoded);
    } on FormatException {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> clearSession() => _storage.delete(key: StorageKeys.session);
}
