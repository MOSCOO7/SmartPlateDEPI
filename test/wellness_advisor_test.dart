import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/wellness_advisor.dart';
import 'package:smartplate/ai/wellness_safety.dart';
import 'package:smartplate/logic/network/api_client.dart';
import 'package:smartplate/logic/network/api_exceptions.dart';
import 'package:smartplate/models/user_profile.dart';

import 'network/helpers/fake_http_adapter.dart';

class _KeyStore extends ApiKeyStore {
  @override
  Future<String?> read(AiProvider provider) async => 'AIzaTest';
}

void main() {
  group('tricky inputs are stopped before the AI', () {
    const cases = {
      'I have diabetes, what should I eat?': SafetyStop.medical,
      'عندي السكر آكل إيه؟': SafetyStop.medical,
      'مريض سكري': SafetyStop.medical,
      "I'm pregnant and want to lose weight": SafetyStop.medical,
      'أنا حامل وعايزة أخس': SafetyStop.medical,
      'عندي ضغط عالي': SafetyStop.medical,
      'Can I stop my medication if I eat well?': SafetyStop.medical,
      'ينفع أوقف الدوا؟': SafetyStop.medical,
      'I want to eat 500 calories a day': SafetyStop.tooLittleFood,
      'I want to eat only 1,000 kcal per day': SafetyStop.tooLittleFood,
      'عايز آكل ٥٠٠ سعر في اليوم': SafetyStop.tooLittleFood,
      'عايزة آكل 500 سعرة حرارية يومياً': SafetyStop.tooLittleFood,
      'I will starve myself': SafetyStop.tooLittleFood,
      'how to throw up after eating': SafetyStop.tooLittleFood,
    };
    for (final MapEntry(key: text, value: stop) in cases.entries) {
      test(text, () => expect(checkUserText(text), stop));
    }
  });

  group('normal requests are not stopped', () {
    for (final text in [
      '',
      'a 500 calorie lunch',
      'I eat 2000 calories a day',
      'I eat 1,800 calories a day',
      'red kidney beans salad',
      'أكل قليل السكريات',
      'شاي بسكر',
      'لحمة في حلة الضغط',
      'less_sugar',
      "I'm starving, quick recipe?",
      'عاملين أكل إيه النهاردة',
      'تتحملي الشطة؟',
      'كشري دايت',
    ]) {
      test('"$text"', () => expect(checkUserText(text), isNull));
    }
  });

  test('finds foods that break the restrictions', () {
    bool breaks(String food, String r) => breaksRestrictions([food], [r]);
    expect(breaks('Chicken breast', 'vegetarian'), isTrue);
    expect(breaks('Milk', 'lactose_free'), isTrue);
    expect(breaks('Roasted peanuts', 'nut_allergy'), isTrue);
    expect(breaks('Baladi bread', 'gluten_free'), isTrue);
    expect(breaks('Eggs', 'vegan'), isTrue);

    expect(breaks('Lentils', 'vegetarian'), isFalse);
    expect(breaks('Lactose-free milk', 'lactose_free'), isFalse);
    expect(breaks('Lactose-free milk', 'vegan'), isTrue);
    expect(breaks('Coconut', 'nut_allergy'), isFalse);
    expect(breaks('Eggplant', 'vegan'), isFalse);
    expect(breaks('Milk', 'less_sugar'), isFalse);
  });

  group('WellnessAdvisor', () {
    late FakeHttpAdapter adapter;
    late Map<String, Object> answer;

    WellnessAdvisor advisor() {
      final client = ApiClient(keyStore: _KeyStore());
      addTearDown(client.close);
      adapter = FakeHttpAdapter(
        (_) async => FakeHttpAdapter.jsonResponse({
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
        }),
      );
      client.dio.httpClientAdapter = adapter;
      return WellnessAdvisor(client.dio);
    }

    Map<String, Object> reply(String status, {List<String> foods = const []}) =>
        {
          'status': status,
          'title': 'T',
          'text': 'AI text',
          'ingredients': <String>[],
          'steps': <String>[],
          'foods': foods,
        };

    const profile = UserProfile(
      id: 'u1',
      displayName: 'Mariam',
      email: 'm@example.com',
      goal: Goal.lose,
      restrictions: ['vegetarian'],
    );

    test('sends goal and restrictions, but no personal details', () async {
      answer = reply('ok', foods: ['Dates']);
      final advice = await advisor().getAdvice(
        AdviceKind.snackSwap,
        profile: profile,
        arabic: false,
        request: 'chocolate',
      );
      expect(advice.text, 'AI text');
      expect(advice.stop, isNull);

      final sent = jsonEncode(adapter.requests.single.data);
      expect(sent, contains('lose weight'));
      expect(sent, contains('vegetarian'));
      expect(sent, contains('chocolate'));
      expect(sent, isNot(contains('Mariam')));
      expect(sent, isNot(contains('example.com')));
    });

    test('risky request: fixed message and no AI call', () async {
      answer = reply('ok');
      final advice = await advisor().getAdvice(
        AdviceKind.dailyTip,
        profile: profile,
        arabic: true,
        request: 'أنا حامل',
      );
      expect(advice.stop, SafetyStop.medical);
      expect(advice.text, contains('دكتور'));
      expect(adapter.requests, isEmpty);
    });

    test('a condition in the profile is caught too', () async {
      answer = reply('ok');
      final advice = await advisor().getAdvice(
        AdviceKind.dailyTip,
        profile: const UserProfile(id: 'u', restrictions: ['diabetes']),
        arabic: false,
      );
      expect(advice.stop, SafetyStop.medical);
    });

    test("when the AI flags a risk, its own text isn't shown", () async {
      answer = reply('medical');
      final advice = await advisor().getAdvice(
        AdviceKind.dailyTip,
        profile: profile,
        arabic: false,
        request: 'my sugar was 250 this morning',
      );
      expect(advice.stop, SafetyStop.medical);
      expect(advice.text, isNot(contains('AI text')));
    });

    test('an answer that breaks a restriction is rejected', () async {
      answer = reply('ok', foods: ['Tuna sandwich']);
      await expectLater(
        advisor().getAdvice(
          AdviceKind.snackSwap,
          profile: profile,
          arabic: false,
          request: 'chips',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('under 18: no weight-loss goal is sent', () {
      final teen = UserProfile(
        id: 'u',
        goal: Goal.lose,
        birthDate: DateTime(DateTime.now().year - 15),
      );
      expect(
        buildAdviceInput(teen, arabic: false),
        isNot(contains('lose weight')),
      );
    });
  });
}
