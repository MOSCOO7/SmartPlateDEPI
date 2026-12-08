import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartplate/ai/ai_provider.dart';
import 'package:smartplate/ai/api_key_store.dart';
import 'package:smartplate/ai/api_key_tester.dart';
import 'package:smartplate/logic/api_key_controller.dart';

const fakeKey = 'AIzaSyFAKE_test_key_0000000000001234';

/// Fake HTTP: returns [status] + [body] and records the last request.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.status, [this.body = '{}', this.error]);
  final int status;
  final String body;
  final DioExceptionType? error;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    last = options;
    if (error != null) {
      throw DioException(requestOptions: options, type: error!);
    }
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

ApiKeyTester testerWith(FakeAdapter a) =>
    ApiKeyTester(Dio()..httpClientAdapter = a);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('mask', () {
    test('shows first 4 and last 4 only', () {
      expect(maskApiKey(fakeKey), 'AIza••••1234');
      expect(maskApiKey(fakeKey).contains('FAKE'), isFalse);
    });
    test('short keys are fully hidden', () {
      expect(maskApiKey('abc'), '••••');
    });
  });

  group('normalize pasted key', () {
    test('trims spaces and newlines', () {
      expect(normalizeApiKey(AiProvider.gemini, '  $fakeKey\n'), fakeKey);
    });
    test('accepts new AI Studio keys that start with AQ.', () {
      const newKey = 'AQ.FAKE-new-format-key_1234567890abcdefghijklmnopqrs';
      expect(normalizeApiKey(AiProvider.gemini, newKey), newKey);
    });
    test('rejects empty, inner spaces and wrong prefix', () {
      Matcher problem(KeyFormatProblem p) => throwsA(
        isA<KeyFormatException>().having((e) => e.problem, 'problem', p),
      );
      expect(
        () => normalizeApiKey(AiProvider.gemini, '   '),
        problem(KeyFormatProblem.empty),
      );
      expect(
        () => normalizeApiKey(AiProvider.gemini, 'AIza abc'),
        problem(KeyFormatProblem.hasSpaces),
      );
      expect(
        () => normalizeApiKey(AiProvider.gemini, 'sk-123456789'),
        problem(KeyFormatProblem.wrongPrefix),
      );
    });
    test('error text never contains the key', () {
      try {
        normalizeApiKey(AiProvider.gemini, 'sk-SECRET-VALUE');
      } on KeyFormatException catch (e) {
        expect(e.toString().contains('SECRET'), isFalse);
      }
    });
  });

  group('test key against Gemini (fake HTTP)', () {
    test('200 → works, key sent in header not URL', () async {
      final a = FakeAdapter(200, '{"models": []}');
      expect(
        await testerWith(a).test(AiProvider.gemini, fakeKey),
        KeyTestResult.works,
      );
      expect(a.last!.headers['x-goog-api-key'], fakeKey);
      expect(a.last!.uri.toString().contains(fakeKey), isFalse);
    });

    test('maps Google errors to clear results', () async {
      final invalid = jsonEncode({
        'error': {
          'code': 400,
          'details': [
            {'reason': 'API_KEY_INVALID'},
          ],
        },
      });
      expect(
        await testerWith(FakeAdapter(400, invalid))
            .test(AiProvider.gemini, fakeKey),
        KeyTestResult.invalidKey,
      );
      expect(
        await testerWith(FakeAdapter(403)).test(AiProvider.gemini, fakeKey),
        KeyTestResult.notAllowed,
      );
      expect(
        await testerWith(FakeAdapter(429)).test(AiProvider.gemini, fakeKey),
        KeyTestResult.rateLimited,
      );
      expect(
        await testerWith(FakeAdapter(500)).test(AiProvider.gemini, fakeKey),
        KeyTestResult.unknownError,
      );
      expect(
        await testerWith(FakeAdapter(0, '', DioExceptionType.connectionError))
            .test(AiProvider.gemini, fakeKey),
        KeyTestResult.noInternet,
      );
    });

    test('every result has an English and Arabic message', () {
      for (final r in KeyTestResult.values) {
        expect(r.messageEn(), isNotEmpty);
        expect(r.messageAr(), isNotEmpty);
      }
    });
  });

  group('settings logic', () {
    ProviderContainer makeContainer(FakeAdapter a) {
      final c = ProviderContainer(
        overrides: [apiKeyTesterProvider.overrideWithValue(testerWith(a))],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('save → masked only; test → works; delete → gone', () async {
      final c = makeContainer(FakeAdapter(200));
      final ctrl = c.read(apiKeySettingsProvider.notifier);

      var s = await c.read(apiKeySettingsProvider.future);
      expect(s.hasKey, isFalse);
      expect(await c.read(hasAiKeyProvider.future), isFalse);

      await ctrl.saveKey('  $fakeKey ');
      s = c.read(apiKeySettingsProvider).value!;
      expect(s.maskedKey, 'AIza••••1234');
      expect(await c.read(hasAiKeyProvider.future), isTrue);

      expect(await ctrl.testKey(), KeyTestResult.works);
      s = c.read(apiKeySettingsProvider).value!;
      expect(s.lastTest, KeyTestResult.works);
      expect(s.testing, isFalse);

      await ctrl.deleteKey();
      s = c.read(apiKeySettingsProvider).value!;
      expect(s.hasKey, isFalse);
      expect(await c.read(hasAiKeyProvider.future), isFalse);
      expect(await ApiKeyStore().read(AiProvider.gemini), isNull);
    });

    test('a saved key is loaded masked on next app start', () async {
      FlutterSecureStorage.setMockInitialValues({'ai_api_key_gemini': fakeKey});
      final c = makeContainer(FakeAdapter(200));
      final s = await c.read(apiKeySettingsProvider.future);
      expect(s.maskedKey, 'AIza••••1234');
    });

    test('no key: AI code gets AiKeyMissingException', () async {
      final c = makeContainer(FakeAdapter(200));
      final readKey = Provider((ref) => readAiKeyOrThrow(ref));
      await expectLater(c.read(readKey), throwsA(isA<AiKeyMissingException>()));
    });
  });
}
