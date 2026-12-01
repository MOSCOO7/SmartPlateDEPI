import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/gemini_meal_parser.dart';
import 'package:smartplate/ai/meal_parse_result.dart';
import 'package:smartplate/ai/meal_parser.dart';
import 'package:smartplate/ai/rule_meal_parser.dart';
import 'package:smartplate/models/food.dart';
import 'package:smartplate/models/nutrients.dart';

// A few real entries from tools/foods/foods.json.
Food food(
  String id,
  String ar,
  String en, {
  List<Portion> portions = const [],
}) => Food(
  id: id,
  nameAr: ar,
  nameEn: en,
  servingSize: 100,
  servingUnit: 'g',
  perServing: const Nutrients(calories: 100),
  portions: portions,
);

Portion portion(String en) => Portion(nameAr: en, nameEn: en, size: 50);

final foods = [
  food('food-2', 'عيش بلدي', 'Baladi bread', portions: [portion('loaf')]),
  food('food-3', 'عيش توست', 'Toast bread', portions: [portion('slice')]),
  food('food-4', 'رز مطبوخ', 'Rice, cooked', portions: [portion('cup')]),
  food(
    'food-6',
    'بيض (مقلي/أومليت بزيت قليل)',
    'Eggs, whole (fried/scrambled, min oil)',
    portions: [portion('egg')],
  ),
  food('food-hnfkvc2esj-ar4o09', 'بيض مقلي', 'Fried egg'),
  food('food-hnf6imejk2-1vmq7e', 'بوفتيك', 'Beefsteak (fried)'),
  food('food-hnlqncazc1-6p9h4d', 'طبق كشري', 'Koshary plate'),
  food(
    'taameya',
    'طعمية',
    'Taameya (Egyptian Falafel)',
    portions: [portion('piece')],
  ),
  food('mahshi-warak-enab', 'محشي ورق عنب', 'Stuffed Vine Leaves'),
];

/// Fake HTTP for Gemini: returns [status] + [body], records the request.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.status, this.body);
  final int status;
  final String body;
  RequestOptions? last;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    last = options;
    calls++;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Wraps [json] the way Gemini's generateContent returns it.
String geminiReply(Object json, {String finishReason = 'STOP'}) => jsonEncode({
  'candidates': [
    {
      'content': {
        'role': 'model',
        'parts': [
          {'text': jsonEncode(json)},
        ],
      },
      'finishReason': finishReason,
    },
  ],
});

Map<String, Object> ok(List<Map<String, Object>> items) => {
  'status': 'ok',
  'reason': '',
  'items': items,
};

Map<String, Object> item(
  String food,
  num quantity,
  String unit, [
  String size = 'none',
]) => {'food': food, 'quantity': quantity, 'unit': unit, 'size': size};

const example = 'طبق كشري صغير وكوباية شاي بسكر';

void main() {
  final rules = RuleMealParser(foods);

  List<Map<String, dynamic>> parsedJson(MealParseResult r) {
    expect(r, isA<MealParsed>(), reason: '$r');
    return [for (final i in (r as MealParsed).items) i.toJson()];
  }

  group('offline rules', () {
    test('Arabic: dual, Arabic digits, attached و', () {
      expect(parsedJson(rules.parse('رغيفين عيش بلدي و٣ طعمية')), [
        {
          'food': 'عيش بلدي',
          'quantity': 2,
          'unit': 'loaf',
          'size': 'none',
          'foodId': 'food-2',
        },
        {
          'food': 'طعمية',
          'quantity': 3,
          'unit': 'piece',
          'size': 'none',
          'foodId': 'taameya',
        },
      ]);
    });

    test('unit word inside the food name + size', () {
      expect(parsedJson(rules.parse('طبق كشري صغير')), [
        {
          'food': 'طبق كشري',
          'quantity': 1,
          'unit': 'plate',
          'size': 'small',
          'foodId': 'food-hnlqncazc1-6p9h4d',
        },
      ]);
    });

    test('English: "a", "of", grams glued to number, partial names', () {
      final items = parsedJson(
        rules.parse('2 eggs, a cup of rice and 150g taameya'),
      );
      expect(items.map((i) => [i['foodId'], i['quantity'], i['unit']]), [
        ['food-6', 2, 'piece'],
        ['food-4', 1, 'cup'],
        ['taameya', 150, 'g'],
      ]);
    });

    test('بيضتين = 2 eggs; معلقة صغيرة = teaspoon; ال is ignored', () {
      final items = parsedJson(rules.parse('بيضتين ومعلقه صغيره من الرز'));
      expect(items[0]['foodId'], 'food-6');
      expect(items[0]['quantity'], 2);
      expect(items[1]['unit'], 'teaspoon');
      expect(items[1]['size'], 'none');
    });

    test('"ورق" is not split into "و" + "رق"', () {
      expect(
        parsedJson(rules.parse('5 صوابع محشي ورق عنب')).single['foodId'],
        'mahshi-warak-enab',
      );
    });

    test('gives up instead of guessing', () {
      // unknown food
      expect(rules.parse(example), isA<MealParseError>());
      // "عيش" fits two foods
      expect(rules.parse('رغيف عيش'), isA<MealParseError>());
      // extra word may change the food
      expect(rules.parse('رز بالشعريه'), isA<MealParseError>());
      // silly amount
      expect(rules.parse('50 طبق كشري'), isA<MealParseError>());
    });
  });

  group('Gemini request', () {
    test('uses JSON mode + schema; user text only in contents', () {
      const userText = 'ساندوتش فول وكوباية عصير';
      final req = buildGeminiMealRequest(userText);
      final config = req['generationConfig'] as Map;
      expect(config['responseMimeType'], 'application/json');
      expect(config['responseJsonSchema'], same(geminiMealSchema));
      expect(jsonEncode(req['contents']), contains(userText));
      expect(jsonEncode(req['systemInstruction']), isNot(contains(userText)));
    });
  });

  group('Gemini reply validation', () {
    MealParseResult check(Object json) =>
        validateGeminiMealJson(jsonEncode(json), example);

    test('valid answer for the example sentence', () {
      final r = check(
        ok([item('كشري', 1, 'plate', 'small'), item('شاي بسكر', 1, 'glass')]),
      );
      expect((r as MealParsed).source, ParseSource.gemini);
      expect(r.items.map((i) => i.toJson()), [
        {'food': 'كشري', 'quantity': 1.0, 'unit': 'plate', 'size': 'small'},
        {'food': 'شاي بسكر', 'quantity': 1.0, 'unit': 'glass', 'size': 'none'},
      ]);
    });

    test('unsure / not_food keep Gemini\'s reason', () {
      final unsure = check({
        'status': 'unsure',
        'reason': 'مش واضح أكلت إيه',
        'items': [],
      });
      expect((unsure as MealParseError).kind, MealParseErrorKind.unsure);
      expect(unsure.messageAr(), 'مش واضح أكلت إيه');

      final notFood = check({'status': 'not_food', 'reason': '', 'items': []});
      expect((notFood as MealParseError).kind, MealParseErrorKind.notFood);
      expect(notFood.messageEn(), isNotEmpty);
    });

    test('rejects broken or made-up answers', () {
      MealParseErrorKind kindOf(MealParseResult r) =>
          (r as MealParseError).kind;
      const ai = MealParseErrorKind.aiError;
      const unsure = MealParseErrorKind.unsure;

      expect(kindOf(validateGeminiMealJson('not json', example)), ai);
      expect(kindOf(check({'status': 'ok', 'items': []})), ai); // no reason
      expect(kindOf(check({'status': 'maybe', 'reason': '', 'items': []})), ai);
      expect(kindOf(check(ok([item('كشري', 1, 'kg')]))), ai); // bad unit
      final quantityAsText = item('كشري', 1, 'plate')..['quantity'] = '1';
      expect(kindOf(check(ok([quantityAsText]))), ai);
      expect(kindOf(check(ok([item('كشري', 0, 'plate')]))), unsure);
      expect(kindOf(check(ok([item('كشري', 30, 'plate')]))), unsure);
      expect(kindOf(check(ok([item('pizza', 1, 'plate')]))), unsure);
      expect(kindOf(check(ok([]))), unsure);
    });

    test('cut-off, blocked or thinking-only replies are not used', () {
      expect(
        extractGeminiText(
          jsonDecode(geminiReply(ok([]), finishReason: 'MAX_TOKENS')),
        ),
        isNull,
      );
      expect(
        extractGeminiText({
          'promptFeedback': {'blockReason': 'SAFETY'},
        }),
        isNull,
      );
      expect(
        extractGeminiText({
          'candidates': [
            {
              'finishReason': 'STOP',
              'content': {
                'parts': [
                  {'text': 'thinking...', 'thought': true},
                  {'text': '{"a":1}'},
                ],
              },
            },
          ],
        }),
        '{"a":1}',
      );
    });
  });

  group('hybrid parser', () {
    MealParser make(FakeAdapter a, {String? key}) => MealParser(
      foods: foods,
      readApiKey: () async => key,
      gemini: GeminiMealParser(dio: Dio()..httpClientAdapter = a),
    );

    final geminiOk = geminiReply(
      ok([item('كشري', 1, 'plate', 'small'), item('شاي بسكر', 1, 'glass')]),
    );

    test('simple text: rules answer, Gemini never called', () async {
      final a = FakeAdapter(200, geminiOk);
      final r = await make(a, key: 'AIzaKEY').parse('رغيفين عيش بلدي');
      expect((r as MealParsed).source, ParseSource.rules);
      expect(a.calls, 0);
    });

    test('hard text + no key → needsAiKey with the unclear words', () async {
      final a = FakeAdapter(200, geminiOk);
      final r = await make(a).parse(example);
      expect((r as MealParseError).kind, MealParseErrorKind.needsAiKey);
      expect(r.detail, contains('شاي'));
      expect(a.calls, 0);
    });

    test('hard text + key → Gemini; key only in header', () async {
      final a = FakeAdapter(200, geminiOk);
      final r = await make(a, key: 'AIzaKEY').parse(example);
      expect((r as MealParsed).source, ParseSource.gemini);
      expect(r.items, hasLength(2));
      expect(a.last!.headers['x-goog-api-key'], 'AIzaKEY');
      expect(a.last!.uri.toString(), isNot(contains('AIzaKEY')));
      expect(a.last!.uri.path, endsWith(':generateContent'));
    });

    test('Gemini HTTP errors become clear errors', () async {
      Future<MealParseErrorKind> kindFor(int status, Object body) async {
        final r = await make(
          FakeAdapter(status, jsonEncode(body)),
          key: 'AIzaKEY',
        ).parse(example);
        return (r as MealParseError).kind;
      }

      expect(
        await kindFor(400, {
          'error': {
            'details': [
              {'reason': 'API_KEY_INVALID'},
            ],
          },
        }),
        MealParseErrorKind.invalidKey,
      );
      expect(await kindFor(400, {'error': {}}), MealParseErrorKind.aiError);
      expect(await kindFor(429, {}), MealParseErrorKind.rateLimited);
      expect(await kindFor(404, {}), MealParseErrorKind.aiError);
    });

    test('empty / too long input never reaches any parser', () async {
      final a = FakeAdapter(200, geminiOk);
      final p = make(a, key: 'AIzaKEY');
      expect(
        ((await p.parse('   ')) as MealParseError).kind,
        MealParseErrorKind.emptyInput,
      );
      expect(
        ((await p.parse('ك' * 301)) as MealParseError).kind,
        MealParseErrorKind.inputTooLong,
      );
      expect(a.calls, 0);
    });
  });
}
