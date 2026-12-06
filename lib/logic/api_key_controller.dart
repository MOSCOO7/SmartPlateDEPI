import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/ai_provider.dart';
import '../ai/api_key_store.dart';
import '../ai/api_key_tester.dart';
import 'network/network_providers.dart';

final apiKeyStoreProvider = Provider<ApiKeyStore>(
  (ref) => ref.watch(networkKeyStoreProvider),
);
final apiKeyTesterProvider = Provider<ApiKeyTester>((ref) {
  final apiClient = ref.watch(apiClientProvider);

  return ApiKeyTester(apiClient.dio);
});

/// What the Settings screen needs to show. Holds only the MASKED key.
class ApiKeyState {
  const ApiKeyState({
    this.provider = AiProvider.gemini,
    this.maskedKey,
    this.testing = false,
    this.lastTest,
  });

  final AiProvider provider;

  /// e.g. "AIza••••1234", or null when no key is saved.
  final String? maskedKey;

  /// True while "Test key" is running (show a spinner, disable the button).
  final bool testing;

  /// Result of the last "Test key", or null if not tested since saving.
  final KeyTestResult? lastTest;

  bool get hasKey => maskedKey != null;

  ApiKeyState copyWith({
    String? maskedKey,
    bool clearKey = false,
    bool? testing,
    KeyTestResult? lastTest,
    bool clearTest = false,
  }) => ApiKeyState(
    provider: provider,
    maskedKey: clearKey ? null : (maskedKey ?? this.maskedKey),
    testing: testing ?? this.testing,
    lastTest: clearTest ? null : (lastTest ?? this.lastTest),
  );
}

/// Logic for the Settings screen's API key section.
///
/// Screen usage:
///   final s = ref.watch(apiKeySettingsProvider);          // AsyncValue of ApiKeyState
///   final c = ref.read(apiKeySettingsProvider.notifier);
///   await c.saveKey(text);   // throws KeyFormatException if it looks wrong
///   await c.testKey();       // then read s.value!.lastTest
///   await c.deleteKey();
class ApiKeySettings extends AsyncNotifier<ApiKeyState> {
  ApiKeyStore get _store => ref.read(apiKeyStoreProvider);

  @override
  Future<ApiKeyState> build() async {
    const provider = AiProvider.gemini;
    final key = await _store.read(provider);
    return ApiKeyState(
      provider: provider,
      maskedKey: key == null ? null : maskApiKey(key),
    );
  }

  ApiKeyState get _current => state.value ?? const ApiKeyState();

  /// Validates, cleans and saves a pasted key. Replaces any old key.
  Future<void> saveKey(String pasted) async {
    final provider = _current.provider;
    final key = normalizeApiKey(provider, pasted); // may throw
    await _store.save(provider, key);
    state = AsyncData(
      _current.copyWith(maskedKey: maskApiKey(key), clearTest: true),
    );
    ref.invalidate(hasAiKeyProvider);
  }

  /// Sends one tiny request to the provider and stores the result in state.
  Future<KeyTestResult?> testKey() async {
    final provider = _current.provider;
    final key = await _store.read(provider);
    if (key == null) return null;

    state = AsyncData(_current.copyWith(testing: true, clearTest: true));
    KeyTestResult? result;
    try {
      result = await ref.read(apiKeyTesterProvider).test(provider, key);
      return result;
    } finally {
      if (ref.mounted) {
        state = AsyncData(_current.copyWith(testing: false, lastTest: result));
      }
    }
  }

  Future<void> deleteKey() async {
    await _store.delete(_current.provider);
    state = AsyncData(_current.copyWith(clearKey: true, clearTest: true));
    ref.invalidate(hasAiKeyProvider);
  }
}

final apiKeySettingsProvider =
    AsyncNotifierProvider<ApiKeySettings, ApiKeyState>(ApiKeySettings.new);

// ---------- For AI features ----------

/// True if the user saved a key. AI buttons can watch this to decide whether
/// to run, or to show [FreeKeyHelp] instead. Non-AI features never need it.
final hasAiKeyProvider = FutureProvider<bool>((ref) async {
  final key = await ref.read(apiKeyStoreProvider).read(AiProvider.gemini);
  return key != null;
});

/// Thrown by [readAiKeyOrThrow] when there's no key.
/// The UI should catch it and show [FreeKeyHelp].
class AiKeyMissingException implements Exception {
  const AiKeyMissingException(this.provider);
  final AiProvider provider;

  @override
  String toString() => 'AiKeyMissingException(${provider.name})';
}

/// For AI code (lib/ai) only: returns the real key to call the AI API.
/// Never show, store or log the returned value.
Future<String> readAiKeyOrThrow(
  Ref ref, [
  AiProvider provider = AiProvider.gemini,
]) async {
  final key = await ref.read(apiKeyStoreProvider).read(provider);
  if (key == null) throw AiKeyMissingException(provider);
  return key;
}
