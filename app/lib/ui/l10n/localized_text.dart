import 'package:flutter/widgets.dart';

/// Multilingual content string mirroring the content-pack contract (`it`, `en`,
/// optional `ne`).
@immutable
class LocalizedString {
  const LocalizedString({required this.en, this.it, this.ne});

  final String? it;
  final String en;
  final String? ne;

  /// Resolves the best explanatory string for [supportLocale].
  ///
  /// When Nepali (`ne`) is requested and absent or blank, returns English and
  /// sets [ResolvedSupportText.isEnglishFallback] to `true` so the UI always
  /// marks the fallback visibly (per `docs/CONTENT.md`).
  ResolvedSupportText resolveForSupportLocale(Locale supportLocale) {
    final code = supportLocale.languageCode;
    if (code == 'ne') {
      final nepali = ne?.trim();
      if (nepali != null && nepali.isNotEmpty) {
        return ResolvedSupportText(
          text: nepali,
          resolvedLocale: const Locale('ne'),
          isEnglishFallback: false,
        );
      }
      return ResolvedSupportText(
        text: en,
        resolvedLocale: const Locale('en'),
        isEnglishFallback: true,
      );
    }
    if (code == 'it') {
      final italian = it?.trim();
      if (italian != null && italian.isNotEmpty) {
        return ResolvedSupportText(
          text: italian,
          resolvedLocale: const Locale('it'),
          isEnglishFallback: false,
        );
      }
    }
    return ResolvedSupportText(
      text: en,
      resolvedLocale: const Locale('en'),
      isEnglishFallback: false,
    );
  }
}

@immutable
class ResolvedSupportText {
  const ResolvedSupportText({
    required this.text,
    required this.resolvedLocale,
    required this.isEnglishFallback,
  });

  final String text;
  final Locale resolvedLocale;
  final bool isEnglishFallback;
}
