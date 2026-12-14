import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'ai_provider.dart';

/// Saves the user's AI API key ON THE DEVICE ONLY, encrypted by
/// flutter_secure_storage (Android Keystore / iOS Keychain).
///
/// Rules for this key — keep them when editing:
///  - NEVER write it to Firestore, analytics, crash reports or logs.
///  - NEVER put it in an exception message or toString().
///  - The UI only ever gets the masked version (see [maskApiKey]).
class ApiKeyStore {
  ApiKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  String _slot(AiProvider provider) => 'ai_api_key_${provider.name}';

  Future<String?> read(AiProvider provider) async {
    final value = await _storage.read(key: _slot(provider));
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> save(AiProvider provider, String key) =>
      _storage.write(key: _slot(provider), value: key);

  Future<void> delete(AiProvider provider) =>
      _storage.delete(key: _slot(provider));
}

/// "AIzaSyD...xyz1234" → "AIza••••1234". Short keys are fully hidden.
String maskApiKey(String key) {
  const dots = '••••';
  if (key.length <= 8) return dots;
  return '${key.substring(0, 4)}$dots${key.substring(key.length - 4)}';
}

/// Why a pasted key was rejected before saving.
enum KeyFormatProblem { empty, hasSpaces, wrongPrefix }

/// Cleans up a pasted key (trims spaces/newlines) and checks it looks right.
/// Returns the cleaned key, or throws [KeyFormatException].
String normalizeApiKey(AiProvider provider, String pasted) {
  final key = pasted.trim();
  if (key.isEmpty) throw const KeyFormatException(KeyFormatProblem.empty);
  if (RegExp(r'\s').hasMatch(key)) {
    throw const KeyFormatException(KeyFormatProblem.hasSpaces);
  }
  final prefixes = provider.keyPrefixes;
  if (prefixes.isNotEmpty && !prefixes.any(key.startsWith)) {
    throw const KeyFormatException(KeyFormatProblem.wrongPrefix);
  }
  return key;
}

class KeyFormatException implements Exception {
  const KeyFormatException(this.problem);
  final KeyFormatProblem problem;

  // Deliberately does not include the key.
  @override
  String toString() => 'KeyFormatException(${problem.name})';
}
