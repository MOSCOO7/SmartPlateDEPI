import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/api_key_tester.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/interceptors/auth_interceptor.dart';

import 'helpers/fake_http_adapter.dart';

class FakeApiKeyStore extends ApiKeyStore {
  FakeApiKeyStore({this.key});

  String? key;
  bool failRead = false;
  int readCount = 0;

  @override
  Future<String?> read(AiProvider provider) async {
    readCount++;

    if (failRead) {
      throw StateError('Storage unavailable');
    }

    return key;
  }

  @override
  Future<void> save(AiProvider provider, String key) async {
    this.key = key;
  }

  @override
  Future<void> delete(AiProvider provider) async {
    key = null;
  }
}

void main() {
  const savedKey = 'AIzaFakeSavedKeyForTesting';
  const explicitKey = 'AIzaFakeExplicitKeyForTesting';

  const geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  late FakeApiKeyStore store;
  late ApiClient client;
  late FakeHttpAdapter adapter;

  setUp(() {
    store = FakeApiKeyStore(key: savedKey);

    client = ApiClient(keyStore: store);

    adapter = FakeHttpAdapter(
      (_) async => FakeHttpAdapter.jsonResponse({'success': true}),
    );

    client.dio.httpClientAdapter = adapter;
  });

  tearDown(() {
    client.close();
  });

  group('AuthInterceptor', () {
    test('attaches saved API key to Gemini requests', () async {
      await client.get(geminiUrl);

      expect(adapter.requests.single.headers['x-goog-api-key'], savedKey);

      expect(store.readCount, 1);
    });

    test('does not attach Gemini key to USDA', () async {
      await client.get('https://api.nal.usda.gov/fdc/v1/foods/search');

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);

      expect(store.readCount, 0);
    });

    test('does not attach Gemini key to Open Food Facts', () async {
      await client.get('https://world.openfoodfacts.org/cgi/search.pl');

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);

      expect(store.readCount, 0);
    });

    test('rejects Gemini requests without a saved key', () async {
      store.key = null;

      await expectLater(
        client.get(geminiUrl),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiErrorType.missingAiKey,
          ),
        ),
      );

      expect(adapter.requestCount, 0);
    });

    test('handles secure storage failures', () async {
      store.failRead = true;

      await expectLater(
        client.get(geminiUrl),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiErrorType.secureStorage,
          ),
        ),
      );

      expect(adapter.requestCount, 0);
    });

    test('uses the explicit key for key testing', () async {
      await client.get(
        geminiUrl,
        options: Options(
          headers: {'x-goog-api-key': explicitKey},
          extra: {AuthInterceptor.useExplicitKey: true},
        ),
      );

      expect(adapter.requests.single.headers['x-goog-api-key'], explicitKey);

      expect(store.readCount, 0);
    });

    test('normal requests replace manually supplied keys', () async {
      await client.get(
        geminiUrl,
        options: Options(headers: {'x-goog-api-key': explicitKey}),
      );

      expect(adapter.requests.single.headers['x-goog-api-key'], savedKey);
    });

    test('removes AI keys from non-Gemini requests', () async {
      await client.get(
        'https://example.com/test',
        options: Options(
          headers: {'x-goog-api-key': explicitKey},
          extra: {AuthInterceptor.useExplicitKey: true},
        ),
      );

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);
    });

    test('does not attach keys to insecure HTTP requests', () async {
      await client.get(
        'http://generativelanguage.googleapis.com/v1beta/models',
      );

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);

      expect(store.readCount, 0);
    });

    test('rejects lookalike Gemini domains', () async {
      await client.get('https://generativelanguage.googleapis.com.example.com');

      expect(adapter.requests.single.headers['x-goog-api-key'], isNull);

      expect(store.readCount, 0);
    });

    test('disables redirects for Gemini requests', () async {
      await client.get(geminiUrl);

      expect(adapter.requests.single.followRedirects, false);
    });

    test('reads the latest saved key for each request', () async {
      await client.get(geminiUrl);

      store.key = explicitKey;

      await client.get(geminiUrl);

      expect(adapter.requests.first.headers['x-goog-api-key'], savedKey);

      expect(adapter.requests.last.headers['x-goog-api-key'], explicitKey);

      expect(store.readCount, 2);
    });

    test('API key tester tests the intended key', () async {
      final tester = ApiKeyTester(client.dio);

      await tester.test(AiProvider.gemini, explicitKey);

      expect(adapter.requestCount, 1);

      expect(adapter.requests.single.headers['x-goog-api-key'], explicitKey);

      expect(store.readCount, 0);
    });
  });
}
