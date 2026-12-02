import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../ai/ai_provider.dart';
import '../../ai/api_key_store.dart';
import 'api_exceptions.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class ApiClient {
  ApiClient({
    ApiKeyStore? keyStore,
    FlutterSecureStorage? storage,
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 30),
  }) : keyStore = keyStore ?? ApiKeyStore(storage) {
    dio = Dio(
      BaseOptions(
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(keyStore: this.keyStore),
      RetryInterceptor(dio: dio, maxRetries: 3),
      SafeLoggingInterceptor(),
    ]);
  }

  final ApiKeyStore keyStore;
  late final Dio dio;

  Future<void> saveGeminiApiKey(String key) async {
    final normalizedKey = normalizeApiKey(AiProvider.gemini, key);

    await keyStore.save(AiProvider.gemini, normalizedKey);
  }

  Future<void> deleteGeminiApiKey() {
    return keyStore.delete(AiProvider.gemini);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException error) {
    return ApiException.fromDio(error);
  }

  void close() {
    dio.close(force: true);
  }
}
