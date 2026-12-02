import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/interceptors/logging_interceptor.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  late Dio dio;
  late List<String> logs;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    logs = [];

    originalDebugPrint = debugPrint;

    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        logs.add(message);
      }
    };

    dio = Dio();

    dio.interceptors.add(SafeLoggingInterceptor());

    dio.httpClientAdapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.jsonResponse({'success': true}),
    );
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
    dio.close(force: true);
  });

  group('SafeLoggingInterceptor', () {
    test('logs the HTTP method and hostname', () async {
      await dio.get('https://example.com/test');

      expect(logs.join('\n'), contains('GET example.com'));
    });

    test('logs the response status code', () async {
      await dio.get('https://example.com/test');

      expect(logs.join('\n'), contains('200 example.com'));
    });

    test('masks Gemini API key headers', () async {
      const secret = 'AIzaFakeSecretGeminiKey';

      await dio.get(
        'https://generativelanguage.googleapis.com/v1beta/models',
        options: Options(headers: {'x-goog-api-key': secret}),
      );

      final output = logs.join('\n');

      expect(output, isNot(contains(secret)));
      expect(output, contains('***MASKED***'));
    });

    test('masks authorization headers', () async {
      const secret = 'FAKE_BEARER_TOKEN';

      await dio.get(
        'https://example.com/test',
        options: Options(headers: {'Authorization': 'Bearer $secret'}),
      );

      expect(logs.join('\n'), isNot(contains(secret)));
    });

    test('masks USDA API key query parameters', () async {
      const secret = 'FAKE_USDA_SECRET_KEY';

      await dio.get(
        'https://api.nal.usda.gov/fdc/v1/foods/search',
        queryParameters: {'api_key': secret, 'query': 'Apple'},
      );

      final output = logs.join('\n');

      expect(output, isNot(contains(secret)));

      expect(output, contains('Query parameters: ***MASKED***'));
    });

    test('does not log sensitive URL paths', () async {
      const secret = 'FAKE_PRIVATE_PATH';

      await dio.get('https://example.com/$secret');

      expect(logs.join('\n'), isNot(contains(secret)));
    });

    test('does not log request bodies', () async {
      const secret = 'PRIVATE_USER_MEAL_DESCRIPTION';

      await dio.post('https://example.com/test', data: {'meal': secret});

      expect(logs.join('\n'), isNot(contains(secret)));
    });

    test('does not log response bodies', () async {
      const secret = 'PRIVATE_RESPONSE_DATA';

      dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'private_data': secret}),
      );

      await dio.get('https://example.com/test');

      expect(logs.join('\n'), isNot(contains(secret)));
    });

    test('logs error status without exposing response data', () async {
      const secret = 'FAKE_SECRET_IN_ERROR_RESPONSE';

      dio.httpClientAdapter = FakeHttpAdapter(
        (_) async =>
            FakeHttpAdapter.jsonResponse({'error': secret}, statusCode: 401),
      );

      await expectLater(
        dio.get('https://example.com/test'),
        throwsA(isA<DioException>()),
      );

      final output = logs.join('\n');

      expect(output, contains('ERROR 401'));
      expect(output, isNot(contains(secret)));
    });

    test('does not expose sensitive exception messages', () async {
      const secret = 'FAKE_SECRET_EXCEPTION_MESSAGE';

      dio.httpClientAdapter = FakeHttpAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: secret,
        );
      });

      await expectLater(
        dio.get('https://example.com/test'),
        throwsA(isA<DioException>()),
      );

      expect(logs.join('\n'), isNot(contains(secret)));
    });
  });
}
