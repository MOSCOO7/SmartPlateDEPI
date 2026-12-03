import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/interceptors/retry_interceptor.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  const url = 'https://example.com/test';

  late Dio dio;

  setUp(() {
    dio = Dio();

    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        maxRetries: 3,
        initialDelay: const Duration(milliseconds: 10),
      ),
    );
  });

  tearDown(() {
    dio.close(force: true);
  });

  group('RetryInterceptor', () {
    test('does not retry successful requests', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'success': true}),
      );

      dio.httpClientAdapter = adapter;

      final response = await dio.get(url);

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 1);
    });

    test('retries a server error and succeeds', () async {
      int attempts = 0;

      final adapter = FakeHttpAdapter((_) async {
        attempts++;

        if (attempts == 1) {
          return FakeHttpAdapter.jsonResponse({
            'error': 'Server error',
          }, statusCode: 500);
        }

        return FakeHttpAdapter.jsonResponse({'success': true});
      });

      dio.httpClientAdapter = adapter;

      final response = await dio.get(url);

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    test('stops after a maximum of three retries', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Server unavailable',
        }, statusCode: 503),
      );

      dio.httpClientAdapter = adapter;

      await expectLater(dio.get(url), throwsA(isA<DioException>()));

      expect(adapter.requestCount, 4);
    });

    test('retries connection failures', () async {
      int attempts = 0;

      final adapter = FakeHttpAdapter((options) async {
        attempts++;

        if (attempts == 1) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            message: 'Simulated connection failure',
          );
        }

        return FakeHttpAdapter.jsonResponse({'success': true});
      });

      dio.httpClientAdapter = adapter;

      final response = await dio.get(url);

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    test('retries connection timeouts', () async {
      int attempts = 0;

      final adapter = FakeHttpAdapter((options) async {
        attempts++;

        if (attempts == 1) {
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          );
        }

        return FakeHttpAdapter.jsonResponse({'success': true});
      });

      dio.httpClientAdapter = adapter;

      final response = await dio.get(url);

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    for (final status in [400, 401, 403, 404, 429]) {
      test('does not retry HTTP $status errors', () async {
        final adapter = FakeHttpAdapter(
          (_) async => FakeHttpAdapter.jsonResponse({
            'error': 'Request failed',
          }, statusCode: status),
        );

        dio.httpClientAdapter = adapter;

        await expectLater(dio.get(url), throwsA(isA<DioException>()));

        expect(adapter.requestCount, 1);
      });
    }

    test('does not retry POST requests by default', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Server error',
        }, statusCode: 500),
      );

      dio.httpClientAdapter = adapter;

      await expectLater(
        dio.post(url, data: {'name': 'Apple'}),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requestCount, 1);
    });

    test('retries POST requests when explicitly enabled', () async {
      int attempts = 0;

      final adapter = FakeHttpAdapter((_) async {
        attempts++;

        if (attempts == 1) {
          return FakeHttpAdapter.jsonResponse({
            'error': 'Server error',
          }, statusCode: 500);
        }

        return FakeHttpAdapter.jsonResponse({'success': true});
      });

      dio.httpClientAdapter = adapter;

      final response = await dio.post(
        url,
        data: {'name': 'Apple'},
        options: Options(extra: {RetryInterceptor.allowRetryKey: true}),
      );

      expect(response.statusCode, 200);
      expect(adapter.requestCount, 2);
    });

    test('increments the retry counter correctly', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Server error',
        }, statusCode: 500),
      );

      dio.httpClientAdapter = adapter;

      await expectLater(dio.get(url), throwsA(isA<DioException>()));

      final retryCounts = adapter.requests.map(
        (request) => request.extra[RetryInterceptor.retryCountKey] ?? 0,
      );

      expect(retryCounts.toList(), [0, 1, 2, 3]);
    });

    test('applies exponential backoff delays', () async {
      final stopwatch = Stopwatch()..start();
      final attemptTimes = <int>[];

      final adapter = FakeHttpAdapter((_) async {
        attemptTimes.add(stopwatch.elapsedMilliseconds);

        return FakeHttpAdapter.jsonResponse({
          'error': 'Server error',
        }, statusCode: 500);
      });

      dio.httpClientAdapter = adapter;

      await expectLater(dio.get(url), throwsA(isA<DioException>()));

      stopwatch.stop();

      expect(attemptTimes.length, 4);

      expect(attemptTimes[1] - attemptTimes[0], greaterThanOrEqualTo(10));

      expect(attemptTimes[2] - attemptTimes[1], greaterThanOrEqualTo(20));

      expect(attemptTimes[3] - attemptTimes[2], greaterThanOrEqualTo(40));
    });

    test('does not retry cancelled requests', () async {
      final adapter = FakeHttpAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
        );
      });

      dio.httpClientAdapter = adapter;

      await expectLater(
        dio.get(url),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );

      expect(adapter.requestCount, 1);
    });

    test('stops retrying when cancelled during backoff', () async {
      dio.interceptors.clear();

      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          maxRetries: 3,
          initialDelay: const Duration(seconds: 1),
        ),
      );

      final cancelToken = CancelToken();

      final adapter = FakeHttpAdapter((_) async {
        Timer(
          const Duration(milliseconds: 50),
          () => cancelToken.cancel('Cancelled by test'),
        );

        return FakeHttpAdapter.jsonResponse({
          'error': 'Server error',
        }, statusCode: 500);
      });

      dio.httpClientAdapter = adapter;

      await expectLater(
        dio.get(url, cancelToken: cancelToken),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );

      expect(adapter.requestCount, 1);
    });
  });
}
