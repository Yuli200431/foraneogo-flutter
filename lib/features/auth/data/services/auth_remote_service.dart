
import 'package:dio/dio.dart';

import '../../../../core/network/api_service.dart';

class AuthRemoteService {
  final ApiService _apiService;

  AuthRemoteService(this._apiService);

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/v1/token',
      queryParameters: {
        'grant_type': 'password',
      },
      data: {
        'email': email,
        'password': password,
      },
      options: Options(
        extra: {'requiresAuth': false},
      ),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/v1/signup',
      data: {
        'email': email,
        'password': password,
      },
      options: Options(
        extra: {'requiresAuth': false},
      ),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> refreshSession(
    String refreshToken,
  ) async {
    final response = await _apiService.post(
      '/auth/v1/token',
      queryParameters: {
        'grant_type': 'refresh_token',
      },
      data: {
        'refresh_token': refreshToken,
      },
      options: Options(
        extra: {'requiresAuth': false},
      ),
    );

    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<void> signOut() async {
    await _apiService.post('/auth/v1/logout');
  }
}
