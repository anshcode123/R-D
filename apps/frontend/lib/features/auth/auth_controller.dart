import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import 'auth_service.dart';
import 'models/auth_user.dart';

enum AuthStatus {
  restoring,
  authenticated,
  unauthenticated,
}

class AuthController extends ChangeNotifier {
  final TokenStorage tokenStorage;
  late final ApiClient apiClient;
  late final AuthService authService;

  AuthStatus status = AuthStatus.restoring;
  AuthUser? currentUser;
  bool isLoading = false;
  String? errorMessage;

  AuthController(this.tokenStorage) {
    apiClient = ApiClient(
      tokenStorage,
      onUnauthorized: handleUnauthorized,
    );
    authService = AuthService(apiClient);
  }

  Future<void> restoreSession() async {
    if (!await tokenStorage.hasToken()) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      currentUser = await authService.getCurrentUser();
      status = AuthStatus.authenticated;
    } on DioException catch (error) {
      await tokenStorage.deleteToken();
      currentUser = null;
      status = AuthStatus.unauthenticated;
      errorMessage =
          error.response?.statusCode == 401
              ? 'Your session has expired. Please log in again.'
              : authService.errorMessage(error);
    } finally {
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final (user, token) = await authService.login(
        email: email,
        password: password,
      );
      await tokenStorage.saveToken(token);

      currentUser = await authService.getCurrentUser();
      status = AuthStatus.authenticated;
      return true;
    } on DioException catch (error) {
      await tokenStorage.deleteToken();
      currentUser = null;
      status = AuthStatus.unauthenticated;
      errorMessage = authService.errorMessage(error);
      return false;
    } on FormatException {
      await tokenStorage.deleteToken();
      errorMessage = 'The server returned an invalid response.';
      return false;
    } on TypeError {
      await tokenStorage.deleteToken();
      errorMessage = 'The server returned an invalid response.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await tokenStorage.deleteToken();
    currentUser = null;
    errorMessage = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void handleUnauthorized() {
    currentUser = null;
    status = AuthStatus.unauthenticated;
    errorMessage = 'Your session has expired. Please log in again.';
    notifyListeners();
  }

  @override
  void dispose() {
    apiClient.dio.close();
    super.dispose();
  }
}
