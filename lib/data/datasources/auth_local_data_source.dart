import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/error/exceptions.dart';

abstract class AuthLocalDataSource {
  Future<void> saveToken(String token);
  Future<String?> getToken();
  Future<void> deleteToken();
  Future<void> saveUser(Map<String, dynamic> user);
  Future<Map<String, dynamic>?> getUser();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> saveToken(String token) async {
    try {
      await secureStorage.write(key: tokenKey, value: token);
    } catch (e) {
      throw CacheException('Failed to save token');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return await secureStorage.read(key: tokenKey);
    } catch (e) {
      throw CacheException('Failed to get token');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await secureStorage.delete(key: tokenKey);
      await secureStorage.delete(key: userKey);
    } catch (e) {
      throw CacheException('Failed to delete token');
    }
  }

  @override
  Future<void> saveUser(Map<String, dynamic> user) async {
    try {
      await secureStorage.write(key: userKey, value: user.toString());
    } catch (e) {
      throw CacheException('Failed to save user');
    }
  }

  @override
  Future<Map<String, dynamic>?> getUser() async {
    try {
      final data = await secureStorage.read(key: userKey);
      return data != null ? {} : null;
    } catch (e) {
      return null;
    }
  }
}

