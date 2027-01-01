import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_interceptor.dart';

class ApiClient {
  late final Dio dio;

  final TokenStorage tokenStorage;

  ApiClient(this.tokenStorage) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: AppConfig.connectionTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.connectionTimeout,
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      ApiInterceptor(tokenStorage),
    );

    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: false,
      ),
    );
  }

  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await dio.get(
      endpoint,
      queryParameters: queryParameters,
    );
  }

  Future<Response> post(
    String endpoint, {
    dynamic data,
  }) async {
    return await dio.post(
      endpoint,
      data: data,
    );
  }

  Future<Response> put(
    String endpoint, {
    dynamic data,
  }) async {
    return await dio.put(
      endpoint,
      data: data,
    );
  }

  Future<Response> patch(
    String endpoint, {
    dynamic data,
  }) async {
    return await dio.patch(
      endpoint,
      data: data,
    );
  }

  Future<Response> delete(String endpoint) async {
    return await dio.delete(endpoint);
  }
}