import 'package:dio/dio.dart';

import '../../../ai/ai_provider.dart';
import '../../../ai/api_key_store.dart';

class MissingAiKeyException implements Exception {
  const MissingAiKeyException();
}

class AiKeyStorageException implements Exception {
  const AiKeyStorageException();
}

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._keyStore});

  final ApiKeyStore _keyStore;

  static const _geminiHost = 'generativelanguage.googleapis.com';

  static const useExplicitKey = 'use_explicit_ai_key';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final uri = options.uri;

    String? explicitKey;

    if (options.extra[useExplicitKey] == true) {
      for (final entry in options.headers.entries) {
        if (entry.key.toLowerCase() == 'x-goog-api-key' &&
            entry.value is String) {
          explicitKey = entry.value as String;
          break;
        }
      }
    }

    // Remove existing AI authentication headers. Build a new map: with
    // removeWhere, the key couldn't be added back (3 tests failed).
    options.headers = {
      for (final e in options.headers.entries)
        if (e.key.toLowerCase() != 'x-goog-api-key') e.key: e.value,
    };

    // Never attach the Gemini key to other services.
    if (uri.scheme != 'https' || uri.host != _geminiHost || uri.port != 443) {
      return handler.next(options);
    }

    try {
      final key = options.extra[useExplicitKey] == true
          ? explicitKey
          : await _keyStore.read(AiProvider.gemini);

      if (key == null || key.trim().isEmpty) {
        return handler.reject(
          DioException(
            requestOptions: options,
            error: const MissingAiKeyException(),
            message: 'Missing AI API key',
          ),
        );
      }

      options.headers['x-goog-api-key'] = key.trim();

      // Prevent credentials from leaking through redirects.
      options.followRedirects = false;

      handler.next(options);
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: const AiKeyStorageException(),
          message: 'Unable to access secure API key storage',
        ),
      );
    }
  }
}
