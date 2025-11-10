import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login(String username, String password);
  Future<AuthModel> getMe(String token);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<AuthModel> login(String username, String password) async {
    try {
      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.login}',
        data: {
          'username': username,
          'password': password,
        },
      );
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Login failed');
    }
  }

  @override
  Future<AuthModel> getMe(String token) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.me}',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return AuthModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to get user info');
    }
  }
}

