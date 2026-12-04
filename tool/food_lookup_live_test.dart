// Looks up 5 foods that aren't in our database, using the real services.
//   flutter test tool/food_lookup_live_test.dart
// Set GEMINI_API_KEY first to include Gemini. Without it, the English names
// below are used in its place.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/food_name_translator.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';
import 'package:smartplate/logic/repositories/custom_foods_repository.dart';
import 'package:smartplate/logic/services/food_lookup_service.dart';

const _foods = {
  'مانجا': StandardFoodName('Mango, raw'),
  'عدس': StandardFoodName('Lentils, cooked'),
  'جمبري': StandardFoodName('Shrimp, cooked'),
  'كرواسون': StandardFoodName('Croissant'),
  'نوتيلا': StandardFoodName('Nutella', packaged: true),
};

class _KeyStore extends ApiKeyStore {
  @override
  Future<String?> read(AiProvider provider) async =>
      Platform.environment['GEMINI_API_KEY'];
}

class _CountingTranslator extends FoodNameTranslator {
  _CountingTranslator(super.dio, {required this.live});
  final bool live;
  int calls = 0;

  @override
  Future<StandardFoodName?> translate(String food) async {
    calls++;
    final name = live ? await super.translate(food) : _foods[food];
    stdout.writeln('$food -> ${name?.name}${live ? '' : ' (preset)'}');
    return name;
  }
}

void main() {
  final live = (Platform.environment['GEMINI_API_KEY'] ?? '').isNotEmpty;
  final repo = FakeCustomFoodsRepository();

  for (final food in _foods.keys) {
    test(food, () async {
      HttpOverrides.global = null;
      final client = ApiClient(
        keyStore: _KeyStore(),
        receiveTimeout: const Duration(seconds: 60),
      );
      addTearDown(client.close);
      final translator = _CountingTranslator(client.dio, live: live);
      final service = FoodLookupService(
        userId: 'test',
        customFoods: repo,
        translator: translator,
        usda: UsdaService(
          apiClient: client,
          apiKey: Platform.environment['USDA_API_KEY'] ?? 'DEMO_KEY',
        ),
        openFoodFacts: OpenFoodFactsService(apiClient: client),
      );

      final found = await service.search(food);
      expect(found, hasLength(1));
      final n = found.single.perServing;
      stdout.writeln(
        '  per 100 ${found.single.servingUnit}: ${n.calories} kcal, '
        'P ${n.proteinG}, C ${n.carbsG}, F ${n.fatG}',
      );

      // Second time: found in the saved foods, with no AI call.
      expect(await service.search(food), hasLength(1));
      expect(translator.calls, 1);
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
