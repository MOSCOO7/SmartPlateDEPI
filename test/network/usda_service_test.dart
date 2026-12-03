import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  const fakeApiKey = 'FAKE_USDA_API_KEY';

  late ApiClient client;
  late UsdaService service;
  late FakeHttpAdapter adapter;

  setUp(() {
    client = ApiClient();

    service = UsdaService(apiClient: client, apiKey: fakeApiKey);

    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.jsonResponse({
        'foods': [
          {
            'fdcId': 123456,
            'description': 'Apple, raw',
            'foodNutrients': [
              {'nutrientName': 'Energy', 'value': 52, 'unitName': 'KCAL'},
            ],
          },
        ],
      }),
    );

    client.dio.httpClientAdapter = adapter;
  });

  tearDown(() {
    client.close();
  });

  group('UsdaService', () {
    test('returns food search results', () async {
      final results = await service.searchFoods('Apple');

      expect(results.length, 1);
      expect(results.first['fdcId'], 123456);
      expect(results.first['description'], 'Apple, raw');
    });

    test('uses the correct USDA endpoint', () async {
      await service.searchFoods('Apple');

      final request = adapter.requests.single;

      expect(request.method, 'GET');
      expect(request.uri.scheme, 'https');
      expect(request.uri.host, 'api.nal.usda.gov');
      expect(request.uri.path, '/fdc/v1/foods/search');
    });

    test('sends the correct query parameters', () async {
      await service.searchFoods('Apple', pageSize: 5);

      final query = adapter.requests.single.queryParameters;

      expect(query['query'], 'Apple');
      expect(query['pageSize'], 5);
      expect(query['api_key'], fakeApiKey);
    });

    test('does not send a Gemini API key', () async {
      await service.searchFoods('Apple');

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);
    });

    test('trims whitespace from search queries', () async {
      await service.searchFoods('  Apple  ');

      expect(adapter.requests.single.queryParameters['query'], 'Apple');
    });

    test('does not request empty search queries', () async {
      final results = await service.searchFoods('   ');

      expect(results, isEmpty);
      expect(adapter.requestCount, 0);
    });

    test('limits the maximum page size', () async {
      await service.searchFoods('Apple', pageSize: 100);

      expect(adapter.requests.single.queryParameters['pageSize'], 50);
    });

    test('limits the minimum page size', () async {
      await service.searchFoods('Apple', pageSize: 0);

      expect(adapter.requests.single.queryParameters['pageSize'], 1);
    });

    test('handles empty food results', () async {
      client.dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'foods': []}),
      );

      final results = await service.searchFoods('Unknown food');

      expect(results, isEmpty);
    });

    test('handles unexpected response formats', () async {
      client.dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'unexpected': true}),
      );

      await expectLater(
        service.searchFoods('Apple'),
        throwsA(isA<ApiException>()),
      );
    });

    test('handles missing USDA API keys', () async {
      final serviceWithoutKey = UsdaService(apiClient: client, apiKey: '');

      await expectLater(
        serviceWithoutKey.searchFoods('Apple'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiErrorType.unauthorized,
          ),
        ),
      );

      expect(adapter.requestCount, 0);
    });

    test('handles quota errors', () async {
      final errorAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Quota exceeded',
        }, statusCode: 429),
      );

      client.dio.httpClientAdapter = errorAdapter;

      await expectLater(
        service.searchFoods('Apple'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiErrorType.quotaReached,
          ),
        ),
      );

      expect(errorAdapter.requestCount, 1);
    });

    test('disables redirects to protect USDA credentials', () async {
      await service.searchFoods('Apple');

      expect(adapter.requests.single.followRedirects, false);
    });
  });
}
