import 'package:dio/dio.dart';

import 'ai_provider.dart';
import '../logic/network/interceptors/auth_interceptor.dart';

/// Result of "Test key".
enum KeyTestResult {
  /// The key works.
  works,

  /// Google says the key is wrong (typo, deleted, or copied badly).
  invalidKey,

  /// The key exists but isn't allowed to use Gemini
  /// (API not enabled, or the key is restricted to other APIs/apps).
  notAllowed,

  /// Key is fine but the free-tier limit was hit. Try again later.
  rateLimited,

  /// Phone is offline or Google couldn't be reached.
  noInternet,

  /// Anything else (Google outage, unexpected reply).
  unknownError,
}

/// Sends one tiny request to check a key. Costs nothing: it only lists one
/// model, it doesn't generate any text.
class ApiKeyTester {
  ApiKeyTester([Dio? dio])
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  // The shared Dio client uses safe, debug-only logging.
  // API keys and request bodies must never be logged.
  final Dio _dio;

  static const _geminiModelsUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  Future<KeyTestResult> test(AiProvider provider, String key) {
    return switch (provider) {
      AiProvider.gemini => _testGemini(key),
    };
  }

  Future<KeyTestResult> _testGemini(String key) async {
    try {
      await _dio.get<Object>(
        _geminiModelsUrl,
        queryParameters: {'pageSize': 1},
        // Key goes in a header, not the URL, so it never shows up in URLs
        // or in DioException messages.
        options: Options(
          headers: {'x-goog-api-key': key},
          extra: {AuthInterceptor.useExplicitKey: true},
          followRedirects: false,
        ),
        // options: Options(headers: {'x-goog-api-key': key}),
      );
      return KeyTestResult.works;
    } on DioException catch (e) {
      return classifyGeminiError(e);
    }
  }
}

/// Turns a failed Gemini request into a [KeyTestResult].
/// Shared by "Test key" and the meal parser.
KeyTestResult classifyGeminiError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return KeyTestResult.noInternet;
    case DioExceptionType.badResponse:
      final status = e.response?.statusCode;
      final reason = geminiErrorReason(e.response?.data);
      if (status == 429) return KeyTestResult.rateLimited;
      if (reason == 'API_KEY_INVALID' || status == 400 || status == 401) {
        return KeyTestResult.invalidKey;
      }
      if (status == 403) return KeyTestResult.notAllowed;
      return KeyTestResult.unknownError;
    default:
      return KeyTestResult.unknownError;
  }
}

/// Google errors look like {"error": {"details": [{"reason": "API_KEY_INVALID"}]}}
String? geminiErrorReason(Object? data) {
  if (data is! Map) return null;
  final details = (data['error'] as Map?)?['details'];
  if (details is! List) return null;
  for (final d in details) {
    if (d is Map && d['reason'] is String) return d['reason'] as String;
  }
  return null;
}

/// Messages for the UI to show after a test.
extension KeyTestResultText on KeyTestResult {
  String messageEn() => switch (this) {
    KeyTestResult.works => 'Key works ✓',
    KeyTestResult.invalidKey =>
      'This key is not valid. Copy it again from AI Studio.',
    KeyTestResult.notAllowed =>
      'This key can\'t use Gemini. Create a new key in AI Studio.',
    KeyTestResult.rateLimited =>
      'Free limit reached for now. Wait a minute and try again.',
    KeyTestResult.noInternet => 'No internet connection. Try again.',
    KeyTestResult.unknownError =>
      'Couldn\'t check the key right now. Try again later.',
  };

  String messageAr() => switch (this) {
    KeyTestResult.works => 'المفتاح شغال ✓',
    KeyTestResult.invalidKey => 'المفتاح ده مش صحيح. انسخه تاني من AI Studio.',
    KeyTestResult.notAllowed =>
      'المفتاح ده مش مسموح له يستخدم Gemini. اعمل مفتاح جديد من AI Studio.',
    KeyTestResult.rateLimited =>
      'وصلت للحد المجاني دلوقتي. استنى دقيقة وجرّب تاني.',
    KeyTestResult.noInternet => 'مفيش إنترنت. جرّب تاني.',
    KeyTestResult.unknownError => 'مقدرناش نختبر المفتاح دلوقتي. جرّب بعدين.',
  };
}
