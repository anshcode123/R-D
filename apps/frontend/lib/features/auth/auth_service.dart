import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'models/auth_user.dart';

class AuthService {
  final ApiClient apiClient;

  const AuthService(this.apiClient);

  Future<(AuthUser user, String token)> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      '/auth/login',
      data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    final token = data['token'] as String;
    return (user, token);
  }

  Future<AuthUser> getCurrentUser() async {
    final response = await apiClient.get('/auth/me');
    final data = response.data['data'] as Map<String, dynamic>;
    return AuthUser.fromJson(data);
  }

  String errorMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'Unable to connect to the server.';
    }

    return 'An unexpected error occurred.';
  }
}
