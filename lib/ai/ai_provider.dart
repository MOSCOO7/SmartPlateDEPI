/// AI providers the user can bring their own key for.
/// Gemini is the default (it has a free tier). Add more here later.
enum AiProvider {
  gemini(
    displayName: 'Google Gemini',
    getKeyUrl: 'https://aistudio.google.com/apikey',
    // Older keys start with AIza, newer AI Studio keys with AQ.
    keyPrefixes: ['AIza', 'AQ.'],
  );

  const AiProvider({
    required this.displayName,
    required this.getKeyUrl,
    this.keyPrefixes = const [],
  });

  final String displayName;

  /// Where the user can create a (free) key.
  final String getKeyUrl;

  /// What keys from this provider start with. Empty: not checked.
  final List<String> keyPrefixes;
}

/// Steps shown when an AI feature is used without a key.
/// The UI decides how to show them (dialog, card...).
class FreeKeyHelp {
  const FreeKeyHelp._();

  static const titleEn = 'Add your free AI key';
  static const titleAr = 'ضيف مفتاح الذكاء الاصطناعي المجاني';

  static const stepsEn = [
    'Open aistudio.google.com/apikey and sign in with your Google account.',
    'Tap "Create API key" and copy it.',
    'Open SmartPlate Settings, paste the key, then tap "Test key".',
  ];

  static const stepsAr = [
    'افتح aistudio.google.com/apikey وسجّل دخول بحساب جوجل.',
    'دوس "Create API key" وانسخ المفتاح.',
    'افتح الإعدادات في SmartPlate، الصق المفتاح، ودوس "اختبار المفتاح".',
  ];

  static String get url => AiProvider.gemini.getKeyUrl;
}
