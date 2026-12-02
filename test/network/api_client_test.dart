import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/interceptors/auth_interceptor.dart';
import 'package:smartplate/logic/network/interceptors/retry_interceptor.dart';
import 'package:smartplate/logic/network/interceptors/logging_interceptor.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  late ApiClient client;

  setUp(() {
    client = ApiClient();
  });

  tearDown(() {
    client.close();
  });

  group('ApiClient configuration', () {
    test('uses the correct default timeouts', () {
      expect(client.dio.options.connectTimeout, const Duration(seconds: 15));

      expect(client.dio.options.receiveTimeout, const Duration(seconds: 30));

      expect(client.dio.options.sendTimeout, const Duration(seconds: 15));
    });

    test('supports custom timeouts', () {
      final customClient = ApiClient(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 10),
      );

      addTearDown(customClient.close);

      expect(
        customClient.dio.options.connectTimeout,
        const Duration(seconds: 5),
      );

      expect(
        customClient.dio.options.receiveTimeout,
        const Duration(seconds: 10),
      );
    });

    test('registers all required interceptors', () {
      final interceptors = client.dio.interceptors;

      expect(interceptors.whereType<AuthInterceptor>().length, 1);

      expect(interceptors.whereType<RetryInterceptor>().length, 1);

      expect(interceptors.whereType<SafeLoggingInterceptor>().length, 1);
    });
  });

  group('ApiClient requests', () {
    test('successfully performs a GET request', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'success': true}),
      );

      client.dio.httpClientAdapter = adapter;

      final response = await client.get<Map<String, dynamic>>(
        'https://example.com/test',
      );

      expect(response.statusCode, 200);
      expect(response.data?['success'], true);
      expect(adapter.requestCount, 1);
    });

    test('successfully performs a POST request', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'created': true}),
      );

      client.dio.httpClientAdapter = adapter;

      final response = await client.post<Map<String, dynamic>>(
        'https://example.com/test',
        data: {'name': 'Apple'},
      );

      expect(response.statusCode, 200);
      expect(response.data?['created'], true);
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.data, {'name': 'Apple'});
    });

    test('converts Dio errors into ApiException', () async {
      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Too many requests',
        }, statusCode: 429),
      );

      client.dio.httpClientAdapter = adapter;

      await expectLater(
        client.get('https://example.com/test'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'error type',
            ApiErrorType.quotaReached,
          ),
        ),
      );

      expect(adapter.requestCount, 1);
    });
  });
}
