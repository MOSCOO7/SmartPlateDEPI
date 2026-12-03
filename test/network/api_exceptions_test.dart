import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/interceptors/auth_interceptor.dart';

void main() {
  const geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  const usdaUrl = 'https://api.nal.usda.gov/fdc/v1/foods/search';

  DioException createError({
    String url = geminiUrl,
    DioExceptionType type = DioExceptionType.badResponse,
    int? statusCode,
    Object? data,
    Object? error,
  }) {
    final request = RequestOptions(path: url);

    return DioException(
      requestOptions: request,
      type: type,
      error: error,
      response: statusCode == null
          ? null
          : Response<dynamic>(
              requestOptions: request,
              statusCode: statusCode,
              data: data,
            ),
    );
  }

  group('ApiException error handling', () {
    test('handles missing AI key', () {
      final exception = ApiException.fromDio(
        createError(error: const MissingAiKeyException()),
      );

      expect(exception.type, ApiErrorType.missingAiKey);
    });

    test('handles secure storage failure', () {
      final exception = ApiException.fromDio(
        createError(error: const AiKeyStorageException()),
      );

      expect(exception.type, ApiErrorType.secureStorage);
    });

    test('handles no internet connection', () {
      final exception = ApiException.fromDio(
        createError(type: DioExceptionType.connectionError),
      );

      expect(exception.type, ApiErrorType.noInternet);
    });

    test('handles connection timeout', () {
      final exception = ApiException.fromDio(
        createError(type: DioExceptionType.connectionTimeout),
      );

      expect(exception.type, ApiErrorType.timeout);
    });

    test('handles send timeout', () {
      final exception = ApiException.fromDio(
        createError(type: DioExceptionType.sendTimeout),
      );

      expect(exception.type, ApiErrorType.timeout);
    });

    test('handles receive timeout', () {
      final exception = ApiException.fromDio(
        createError(type: DioExceptionType.receiveTimeout),
      );

      expect(exception.type, ApiErrorType.timeout);
    });

    test('handles invalid Gemini API key with 401', () {
      final exception = ApiException.fromDio(createError(statusCode: 401));

      expect(exception.type, ApiErrorType.invalidAiKey);
      expect(exception.statusCode, 401);
    });

    test('handles invalid Gemini API key with 400', () {
      final exception = ApiException.fromDio(
        createError(
          statusCode: 400,
          data: {
            'error': {
              'message': 'API key not valid',
              'details': [
                {'reason': 'API_KEY_INVALID'},
              ],
            },
          },
        ),
      );

      expect(exception.type, ApiErrorType.invalidAiKey);
    });

    test('handles Gemini authorization failure', () {
      final exception = ApiException.fromDio(createError(statusCode: 403));

      expect(exception.type, ApiErrorType.invalidAiKey);
    });

    test('distinguishes USDA authorization errors', () {
      final exception = ApiException.fromDio(
        createError(url: usdaUrl, statusCode: 403),
      );

      expect(exception.type, ApiErrorType.unauthorized);
    });

    test('handles quota exceeded with 429', () {
      final exception = ApiException.fromDio(createError(statusCode: 429));

      expect(exception.type, ApiErrorType.quotaReached);
    });

    test('handles resource exhausted response', () {
      final exception = ApiException.fromDio(
        createError(
          statusCode: 429,
          data: {
            'error': {'status': 'RESOURCE_EXHAUSTED'},
          },
        ),
      );

      expect(exception.type, ApiErrorType.quotaReached);
    });

    test('handles internal server errors', () {
      final exception = ApiException.fromDio(createError(statusCode: 500));

      expect(exception.type, ApiErrorType.serverError);
    });

    test('handles service unavailable errors', () {
      final exception = ApiException.fromDio(createError(statusCode: 503));

      expect(exception.type, ApiErrorType.serverError);
    });

    test('handles cancelled requests', () {
      final exception = ApiException.fromDio(
        createError(type: DioExceptionType.cancel),
      );

      expect(exception.type, ApiErrorType.cancelled);
    });

    test('handles unexpected errors', () {
      final exception = ApiException.fromDio(createError(statusCode: 404));

      expect(exception.type, ApiErrorType.unknown);
    });

    test('does not expose sensitive server error messages', () {
      const sensitiveValue = 'FAKE_SECRET_API_KEY';

      final exception = ApiException.fromDio(
        createError(
          statusCode: 400,
          data: {
            'error': {'message': sensitiveValue},
          },
        ),
      );

      expect(exception.toString(), isNot(contains(sensitiveValue)));
    });
  });
}
