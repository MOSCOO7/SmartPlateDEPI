import '../models/food.dart' show normalizeArabic;

/// Makes text easy to compare: lowercase, Arabic letters unified
/// (أ/إ/آ→ا, ة→ه, ى→ي, no tashkeel), Arabic digits → 0-9, punctuation removed,
/// and numbers split from words ("200g" → "200 g", "و٣" → "و 3").
String normalizeForMatching(String s) {
  var t = normalizeArabic(s.toLowerCase());
  t = t.replaceAllMapped(
    RegExp('[٠-٩]'),
    (m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
  );
  t = t.replaceAllMapped(
    RegExp('[۰-۹]'),
    (m) => '${m[0]!.codeUnitAt(0) - 0x06F0}',
  );
  t = t.replaceAll('٫', '.');
  t = t.replaceAll(RegExp(r'[^\p{L}\p{N}\s.]', unicode: true), ' ');
  t = t.replaceAll(RegExp(r'(?<!\d)\.|\.(?!\d)'), ' ');
  t = t.replaceAllMapped(
    RegExp(r'(\d)(\p{L})', unicode: true),
    (m) => '${m[1]} ${m[2]}',
  );
  t = t.replaceAllMapped(
    RegExp(r'(\p{L})(\d)', unicode: true),
    (m) => '${m[1]} ${m[2]}',
  );
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Removes the Arabic article: "الكشري" → "كشري".
String stripArticle(String word) =>
    word.length > 3 && word.startsWith('ال') ? word.substring(2) : word;

bool hasArabic(String s) => RegExp('[؀-ۿ]').hasMatch(s);
