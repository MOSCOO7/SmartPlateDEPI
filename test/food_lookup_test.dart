import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/food_name_translator.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/logic/network/services/open_food_facts_service.dart';
import 'package:smartplate/logic/network/services/usda_service.dart';
import 'package:smartplate/logic/repositories/custom_foods_repository.dart';
import 'package:smartplate/logic/repositories/fake_repositories.dart';
import 'package:smartplate/logic/services/food_lookup_service.dart';
import 'package:smartplate/logic/services/food_matcher.dart';
import 'package:smartplate/logic/services/meal_logging_service.dart';

import 'network/helpers/fake_http_adapter.dart';

class _KeyStore extends ApiKeyStore {
  _KeyStore(this.key);
  final String? key;
  @override
  Future<String?> read(AiProvider provider) async => key;
}

Map<String, Object> _usda(String name, num kcal, {int energyId = 1008}) => {
  'description': name,
  'dataType': 'SR Legacy',
  'foodNutrients': [
    {'nutrientId': energyId, 'value': kcal},
    {'nutrientId': 1003, 'value': 2},
    {'nutrientId': 1005, 'value': 8.5},
    {'nutrientId': 1004, 'value': 14.7},
  ],
};

Map<String, Object> _gemini(Object answer) => {
  'candidates': [
    {
      'finishReason': 'STOP',
      'content': {
        'parts': [
          {'text': jsonEncode(answer)},
        ],
      },
    },
  ],
};

const _avocado = {'known': true, 'packaged': false, 'name': 'Avocado, raw'};

void main() {
  late List<String> hosts; // every server contacted, in order
  late FakeCustomFoodsRepository saved;
  late Map<String, Future<ResponseBody> Function()> replies;

  const gemini = 'generativelanguage.googleapis.com';
  const usda = 'api.nal.usda.gov';
  const off = 'world.openfoodfacts.org';

  Future<ResponseBody> Function() ok(Object body) =>
      () async => FakeHttpAdapter.jsonResponse(body);

  FoodLookupService service({String? key = 'AIzaTest'}) {
    final client = ApiClient(keyStore: _KeyStore(key));
    addTearDown(client.close);
    client.dio.httpClientAdapter = FakeHttpAdapter((o) {
      hosts.add(o.uri.host);
      return replies[o.uri.host]!();
    });
    return FoodLookupService(
      userId: 'u1',
      customFoods: saved,
      translator: FoodNameTranslator(client.dio),
      usda: UsdaService(apiClient: client, apiKey: 'k'),
      openFoodFacts: OpenFoodFactsService(apiClient: client),
    );
  }

  setUp(() {
    hosts = [];
    saved = FakeCustomFoodsRepository();
    replies = {
      gemini: ok(_gemini(_avocado)),
      usda: ok({
        'foods': [_usda('Avocado dressing', 427), _usda('Avocados, raw', 160)],
      }),
    };
  });

  test('looks up once, then finds the saved food with no calls', () async {
    final s = service();
    final first = await s.search('أفوكادو');
    expect(first.single.perServing.calories, 160);
    expect(first.single.nameAr, 'أفوكادو');
    expect(first.single.verified, isFalse);
    expect(hosts, [gemini, usda]);

    final again = await s.search(' افوكادو ');
    expect(again.single.perServing.calories, 160);
    expect(hosts, [gemini, usda]);
  });

  test("works inside Mohamed's MealLoggingService", () async {
    final logging = MealLoggingService(
      foodsRepository: FakeFoodsRepository(),
      mealsRepository: FakeMealsRepository(),
      externalFoodSearch: service().search,
    );
    final item = await logging.buildItem(
      const ParsedFoodItem(food: 'أفوكادو', quantity: 50, unit: MealUnit.g),
    );
    expect(item.nutrients.calories, 80);
  });

  test('not a food: nothing is searched or saved', () async {
    replies[gemini] = ok(
      _gemini({'known': false, 'packaged': false, 'name': ''}),
    );
    expect(await service().search('كرسي'), isEmpty);
    expect(hosts, [gemini]);
    expect(saved.saved, isEmpty);
  });

  test('only different foods found: nothing is saved', () async {
    replies[usda] = ok({
      'foods': [_usda('Avocado dressing', 427)],
    });
    expect(await service().search('أفوكادو'), isEmpty);
    expect(saved.saved, isEmpty);
  });

  test('packaged product: Open Food Facts, then USDA if it is down', () async {
    replies[gemini] = ok(
      _gemini({'known': true, 'packaged': true, 'name': 'Nutella'}),
    );
    replies[off] = ok({
      'products': [
        {
          'product_name': 'Nutella',
          'brands': 'Ferrero',
          'nutriments': {
            'energy-kcal_100g': 539,
            'proteins_100g': 6.3,
            'carbohydrates_100g': 57.5,
            'fat_100g': 30.9,
          },
        },
      ],
    });
    expect((await service().search('نوتيلا')).single.perServing.calories, 539);
    expect(hosts, [gemini, off]);

    saved.saved.clear();
    replies[off] = () async =>
        FakeHttpAdapter.jsonResponse({}, statusCode: 404);
    replies[usda] = ok({
      'foods': [_usda('NUTELLA, HAZELNUT SPREAD', 541)],
    });
    expect((await service().search('نوتيلا')).single.perServing.calories, 541);
  });

  test('no AI key: Arabic asks for a key, English still works', () async {
    final s = service(key: null);
    await expectLater(
      s.search('أفوكادو'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.type,
          'type',
          ApiErrorType.missingAiKey,
        ),
      ),
    );
    expect((await s.search('avocado')).single.perServing.calories, 160);
    expect(hosts, [usda]);
  });

  test('Gemini busy (503): reported as busy, not as a key problem', () async {
    replies[gemini] = () async =>
        FakeHttpAdapter.jsonResponse({}, statusCode: 503);
    await expectLater(
      service().search('أفوكادو'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.type,
          'type',
          ApiErrorType.serverError,
        ),
      ),
    );
  });

  test('picks the right food, not the first one', () {
    FoodCandidate c(String n) => FoodCandidate.fromUsda(_usda(n, 100))!;
    String? pick(String q, List<String> names) =>
        pickBestMatch(q, names.map(c))?.name;

    expect(
      pick('Salmon, cooked', [
        'Salmon nuggets, cooked as purchased, unheated',
        'Fish, salmon, pink, cooked, dry heat',
      ]),
      'Fish, salmon, pink, cooked, dry heat',
    );
    expect(
      pick('Quinoa, cooked', ['Quinoa, uncooked', 'Quinoa, cooked']),
      'Quinoa, cooked',
    );
    expect(pick('Mango, raw', ['Mango nectar']), isNull);
  });

  test('reads calories when only the newer USDA fields exist', () {
    final food = FoodCandidate.fromUsda(_usda('X', 206, energyId: 2048));
    expect(food!.per100.calories, 206);
  });
}
