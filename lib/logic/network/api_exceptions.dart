import 'package:dio/dio.dart';

import 'interceptors/auth_interceptor.dart';

enum ApiErrorType {
  noInternet,
  timeout,
  missingAiKey,
  invalidAiKey,
  secureStorage,
  unauthorized,
  quotaReached,
  serverError,
  cancelled,
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.type = ApiErrorType.unknown,
  });

  final String message;
  final int? statusCode;
  final ApiErrorType type;

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    final isGemini =
        e.requestOptions.uri.host == 'generativelanguage.googleapis.com';

    if (e.error is MissingAiKeyException) {
      return const ApiException(
        'Please add your AI API key in Settings.',
        type: ApiErrorType.missingAiKey,
      );
    }

    if (e.error is AiKeyStorageException) {
      return const ApiException(
        'Unable to access your saved AI API key.',
        type: ApiErrorType.secureStorage,
      );
    }

    if (e.type == DioExceptionType.cancel) {
      return const ApiException(
        'The request was cancelled.',
        type: ApiErrorType.cancelled,
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(
        'No internet connection or service unreachable. '
        'Please try again.',
        type: ApiErrorType.noInternet,
      );
    }

    if ({
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    }.contains(e.type)) {
      return const ApiException(
        'The connection timed out. Please try again.',
        type: ApiErrorType.timeout,
      );
    }

    final message = _extractMessage(data);
    final reason = _extractReason(data);

    if (status == 429 ||
        reason == 'RESOURCE_EXHAUSTED' ||
        message.contains('quota') ||
        message.contains('resource_exhausted')) {
      return ApiException(
        'The API usage quota has been reached. '
        'Please try again later.',
        statusCode: status,
        type: ApiErrorType.quotaReached,
      );
    }

    if (isGemini &&
        (status == 401 ||
            status == 403 ||
            reason == 'API_KEY_INVALID' ||
            message.contains('api key not valid') ||
            message.contains('invalid api key'))) {
      return ApiException(
        'Your AI API key is invalid or not authorized. '
        'Please check it in Settings.',
        statusCode: status,
        type: ApiErrorType.invalidAiKey,
      );
    }

    if (status == 401 || status == 403) {
      return ApiException(
        'Access to this service was denied. '
        'Please check the service credentials.',
        statusCode: status,
        type: ApiErrorType.unauthorized,
      );
    }

    if (status != null && status >= 500) {
      return ApiException(
        'The service is temporarily unavailable. '
        'Please try again later.',
        statusCode: status,
        type: ApiErrorType.serverError,
      );
    }

    return ApiException(
      'Something went wrong while contacting the service. '
      'Please try again.',
      statusCode: status,
      type: ApiErrorType.unknown,
    );
  }

  static String _extractMessage(Object? data) {
    if (data is! Map) {
      return '';
    }

    final error = data['error'];

    if (error is Map) {
      return error['message']?.toString().toLowerCase() ?? '';
    }

    return data['message']?.toString().toLowerCase() ?? '';
  }

  static String? _extractReason(Object? data) {
    if (data is! Map) {
      return null;
    }

    final error = data['error'];

    if (error is! Map) {
      return null;
    }

    final details = error['details'];

    if (details is List) {
      for (final detail in details) {
        if (detail is Map && detail['reason'] is String) {
          return detail['reason'] as String;
        }
      }
    }

    return error['status']?.toString();
  }
}
