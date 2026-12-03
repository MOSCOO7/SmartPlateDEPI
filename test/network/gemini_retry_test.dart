import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/gemini_meal_parser.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/network/interceptors/retry_interceptor.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  group('Gemini parser retry integration', () {
    late Dio dio;

    setUp(() {
      dio = Dio();

      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          maxRetries: 3,
          initialDelay: const Duration(milliseconds: 1),
        ),
      );
    });

    tearDown(() {
      dio.close(force: true);
    });

    test('retries a temporary server failure', () async {
      int attempts = 0;

      final adapter = FakeHttpAdapter((options) async {
        attempts++;

        if (attempts == 1) {
          return FakeHttpAdapter.jsonResponse({
            'error': {'message': 'Service unavailable'},
          }, statusCode: 503);
        }

        return FakeHttpAdapter.jsonResponse({
          'candidates': [
            {
              'finishReason': 'STOP',
              'content': {
                'parts': [
                  {
                    'text': jsonEncode({
                      'status': 'ok',
                      'reason': '',
                      'items': [
                        {
                          'food': 'eggs',
                          'quantity': 2,
                          'unit': 'piece',
                          'size': 'none',
                        },
                      ],
                    }),
                  },
                ],
              },
            },
          ],
        });
      });

      dio.httpClientAdapter = adapter;

      final parser = GeminiMealParser(dio: dio);

      final result = await parser.parse('I ate two eggs', 'AIzaFakeTestingKey');

      expect(result, isA<MealParsed>());
      expect(attempts, 2);

      expect(
        adapter.requests.first.extra[RetryInterceptor.allowRetryKey],
        isTrue,
      );
    });

    test('stops after a maximum of three retries', () async {
      final adapter = FakeHttpAdapter((options) async {
        return FakeHttpAdapter.jsonResponse({
          'error': {'message': 'Service unavailable'},
        }, statusCode: 503);
      });

      dio.httpClientAdapter = adapter;

      final parser = GeminiMealParser(dio: dio);

      final result = await parser.parse('I ate two eggs', 'AIzaFakeTestingKey');

      expect(result, isA<MealParseError>());
      expect(adapter.requestCount, 4);
    });

    test('does not retry quota errors', () async {
      final adapter = FakeHttpAdapter((options) async {
        return FakeHttpAdapter.jsonResponse({
          'error': {
            'message': 'Quota exceeded',
            'status': 'RESOURCE_EXHAUSTED',
          },
        }, statusCode: 429);
      });

      dio.httpClientAdapter = adapter;

      final parser = GeminiMealParser(dio: dio);

      final result = await parser.parse('I ate two eggs', 'AIzaFakeTestingKey');

      expect(result, isA<MealParseError>());
      expect(adapter.requestCount, 1);
    });
  });
}
