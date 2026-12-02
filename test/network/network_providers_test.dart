import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/logic/api_key_controller.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/network_providers.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';

import 'helpers/fake_http_adapter.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [usdaApiKeyProvider.overrideWithValue('FAKE_USDA_API_KEY')],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('Networking providers', () {
    test('provides an ApiClient instance', () {
      final client = container.read(apiClientProvider);

      expect(client, isA<ApiClient>());
    });

    test('reuses the same ApiClient instance', () {
      final first = container.read(apiClientProvider);
      final second = container.read(apiClientProvider);

      expect(identical(first, second), true);
    });

    test('provides a shared API key store', () {
      final store = container.read(networkKeyStoreProvider);
      final client = container.read(apiClientProvider);

      expect(store, isA<ApiKeyStore>());
      expect(identical(client.keyStore, store), true);
    });

    test('API key settings use the same key store', () {
      final networkStore = container.read(networkKeyStoreProvider);

      final settingsStore = container.read(apiKeyStoreProvider);

      expect(identical(networkStore, settingsStore), true);
    });

    test('provides a USDA service instance', () {
      final service = container.read(usdaServiceProvider);

      expect(service, isA<UsdaService>());
    });

    test('provides an Open Food Facts service instance', () {
      final service = container.read(openFoodFactsServiceProvider);

      expect(service, isA<OpenFoodFactsService>());
    });

    test('supports overriding the USDA API key', () {
      final key = container.read(usdaApiKeyProvider);

      expect(key, 'FAKE_USDA_API_KEY');
    });

    test('USDA uses the shared Dio client', () async {
      final client = container.read(apiClientProvider);

      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'foods': [
            {'description': 'Apple'},
          ],
        }),
      );

      client.dio.httpClientAdapter = adapter;

      final service = container.read(usdaServiceProvider);

      final results = await service.searchFoods('Apple');

      expect(results.length, 1);
      expect(adapter.requestCount, 1);

      expect(
        adapter.requests.single.queryParameters['api_key'],
        'FAKE_USDA_API_KEY',
      );
    });

    test('Open Food Facts uses the shared Dio client', () async {
      final client = container.read(apiClientProvider);

      final adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
          'products': [
            {'product_name': 'Milk'},
          ],
        }),
      );

      client.dio.httpClientAdapter = adapter;

      final service = container.read(openFoodFactsServiceProvider);

      final results = await service.searchFoods('Milk');

      expect(results.length, 1);
      expect(adapter.requestCount, 1);
    });

    test('both food services use the same networking client', () async {
      final client = container.read(apiClientProvider);

      final adapter = FakeHttpAdapter((request) async {
        if (request.uri.host == 'api.nal.usda.gov') {
          return FakeHttpAdapter.jsonResponse({
            'foods': [
              {'description': 'Apple'},
            ],
          });
        }

        return FakeHttpAdapter.jsonResponse({
          'products': [
            {'product_name': 'Milk'},
          ],
        });
      });

      client.dio.httpClientAdapter = adapter;

      final usda = container.read(usdaServiceProvider);

      final openFoodFacts = container.read(openFoodFactsServiceProvider);

      final usdaResults = await usda.searchFoods('Apple');

      final offResults = await openFoodFacts.searchFoods('Milk');

      expect(usdaResults.length, 1);
      expect(offResults.length, 1);
      expect(adapter.requestCount, 2);

      expect(adapter.requests.first.uri.host, 'api.nal.usda.gov');

      expect(adapter.requests.last.uri.host, 'world.openfoodfacts.org');
    });
  });
}
