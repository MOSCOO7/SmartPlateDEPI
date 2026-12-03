import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/api_key_tester.dart';
import 'package:smartplate/ai/gemini_meal_parser.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';

class LiveTestKeyStore extends ApiKeyStore {
  LiveTestKeyStore(this.key);

  String? key;

  @override
  Future<String?> read(AiProvider provider) async => key;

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
  TestWidgetsFlutterBinding.ensureInitialized();

  final apiKey = Platform.environment['GEMINI_API_KEY'] ?? '';

  late LiveTestKeyStore keyStore;
  late ApiClient client;

  const modelsUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  setUp(() {
    HttpOverrides.global = null;

    if (apiKey.trim().isEmpty) {
      fail('GEMINI_API_KEY environment variable is missing.');
    }

    keyStore = LiveTestKeyStore(apiKey);
    //client = ApiClient(keyStore: keyStore);
    client = ApiClient(
      keyStore: keyStore,
      receiveTimeout: const Duration(seconds: 90),
    );
  });

  tearDown(() {
    client.close();
  });

  test('01 - Valid Gemini API key', () async {
    final tester = ApiKeyTester(client.dio);

    final result = await tester.test(AiProvider.gemini, apiKey);

    expect(result, KeyTestResult.works);

    stdout.writeln('[PASS] Gemini API key is valid.');
  });

  test('02 - Authentication interceptor and available models', () async {
    final response = await client.get<dynamic>(
      modelsUrl,
      queryParameters: {'pageSize': 100},
    );

    expect(response.statusCode, 200);
    expect(response.data, isA<Map>());

    final models = response.data['models'];

    expect(models, isA<List>());
    expect(models, isNotEmpty);

    stdout.writeln('[PASS] Authentication interceptor works.');
    stdout.writeln('Available Gemini generation models:');

    for (final model in models as List) {
      if (model is Map) {
        final methods = model['supportedGenerationMethods'];

        if (methods is List && methods.contains('generateContent')) {
          stdout.writeln(' - ${model['name']}');
        }
      }
    }
  });

  test('03 - Invalid Gemini API key', () async {
    final tester = ApiKeyTester(client.dio);

    final result = await tester.test(AiProvider.gemini, 'AIzaInvalidTestKey');

    expect(result, KeyTestResult.invalidKey);

    stdout.writeln('[PASS] Invalid API key correctly rejected.');
  });

  test('04 - Missing Gemini API key', () async {
    await keyStore.delete(AiProvider.gemini);

    await expectLater(
      client.get<dynamic>(modelsUrl),
      throwsA(
        isA<ApiException>().having(
          (error) => error.type,
          'error type',
          ApiErrorType.missingAiKey,
        ),
      ),
    );

    stdout.writeln('[PASS] Missing API key correctly handled.');
  });

  test('05 - Live Gemini meal parsing', () async {
    //final parser = GeminiMealParser(dio: client.dio);
    final parser = GeminiMealParser(
      dio: client.dio,
      model: 'gemini-3.5-flash-lite',
    );

    stdout.writeln('Testing model: ${parser.model}');

    final result = await parser.parse(
      'I ate two boiled eggs and 100 grams of rice',
      apiKey,
    );

    if (result is MealParseError) {
      fail(
        'Gemini meal parsing returned an error. '
        'Check the model availability and API quota.',
      );
    }

    expect(result, isNot(isA<MealParseError>()));

    stdout.writeln('[PASS] Gemini meal parsing completed.');
    stdout.writeln('Result type: ${result.runtimeType}');
  });
}
