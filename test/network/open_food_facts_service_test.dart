import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  late ApiClient client;
  late OpenFoodFactsService service;
  late FakeHttpAdapter adapter;

  setUp(() {
    client = ApiClient();

    service = OpenFoodFactsService(apiClient: client);

    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.jsonResponse({
        'products': [
          {
            'code': '123456789',
            'product_name': 'Chocolate Milk',
            'brands': 'Example Brand',
            'nutriments': {
              'energy-kcal_100g': 85,
              'proteins_100g': 3.5,
              'carbohydrates_100g': 12,
              'fat_100g': 2,
            },
          },
        ],
      }),
    );

    client.dio.httpClientAdapter = adapter;
  });

  tearDown(() {
    client.close();
  });

  group('OpenFoodFactsService', () {
    test('returns product search results', () async {
      final results = await service.searchFoods('Chocolate Milk');

      expect(results.length, 1);
      expect(results.first['product_name'], 'Chocolate Milk');

      expect(results.first['code'], '123456789');
    });

    test('preserves nutritional information', () async {
      final results = await service.searchFoods('Milk');

      final nutrients = results.first['nutriments'] as Map;

      expect(nutrients['energy-kcal_100g'], 85);
      expect(nutrients['proteins_100g'], 3.5);
      expect(nutrients['carbohydrates_100g'], 12);
      expect(nutrients['fat_100g'], 2);
    });

    test('uses the correct Open Food Facts endpoint', () async {
      await service.searchFoods('Milk');

      final request = adapter.requests.single;

      expect(request.method, 'GET');
      expect(request.uri.scheme, 'https');
      expect(request.uri.host, 'world.openfoodfacts.org');
      expect(request.uri.path, '/cgi/search.pl');
    });

    test('sends the correct search parameters', () async {
      await service.searchFoods('Milk', pageSize: 5);

      final query = adapter.requests.single.queryParameters;

      expect(query['search_terms'], 'Milk');
      expect(query['search_simple'], 1);
      expect(query['action'], 'process');
      expect(query['json'], 1);
      expect(query['page_size'], 5);
    });

    test('requests the required product fields', () async {
      await service.searchFoods('Milk');

      final fields =
          adapter.requests.single.queryParameters['fields'] as String;

      expect(fields, contains('product_name'));
      expect(fields, contains('nutriments'));
      expect(fields, contains('brands'));
      expect(fields, contains('code'));
    });

    test('includes a custom User-Agent', () async {
      await service.searchFoods('Milk');

      final headers = adapter.requests.single.headers;

      final userAgent = headers.entries
          .firstWhere((entry) => entry.key.toLowerCase() == 'user-agent')
          .value;

      expect(userAgent, 'SmartPlateDEPI/1.0');
    });

    test('does not send a Gemini API key', () async {
      await service.searchFoods('Milk');

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);
    });

    test('trims whitespace from search queries', () async {
      await service.searchFoods('  Milk  ');

      expect(adapter.requests.single.queryParameters['search_terms'], 'Milk');
    });

    test('does not request empty search queries', () async {
      final results = await service.searchFoods('   ');

      expect(results, isEmpty);
      expect(adapter.requestCount, 0);
    });

    test('limits the maximum page size', () async {
      await service.searchFoods('Milk', pageSize: 100);

      expect(adapter.requests.single.queryParameters['page_size'], 50);
    });

    test('limits the minimum page size', () async {
      await service.searchFoods('Milk', pageSize: 0);

      expect(adapter.requests.single.queryParameters['page_size'], 1);
    });

    test('handles empty product results', () async {
      client.dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'products': []}),
      );

      final results = await service.searchFoods('Unknown food');

      expect(results, isEmpty);
    });

    test('handles unexpected response formats', () async {
      client.dio.httpClientAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({'unexpected': true}),
      );

      await expectLater(
        service.searchFoods('Milk'),
        throwsA(isA<ApiException>()),
      );
    });

    test('handles rate limit errors', () async {
      final errorAdapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'error': 'Too many requests',
        }, statusCode: 429),
      );

      client.dio.httpClientAdapter = errorAdapter;

      await expectLater(
        service.searchFoods('Milk'),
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
  });
}
