import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One word form found in the official questions (e.g. `raffigurato`) with
/// its dictionary base form, word type, English meaning and grammar note.
@immutable
class GlossaryForm {
  const GlossaryForm({
    required this.form,
    required this.lemma,
    required this.pos,
    required this.meaningEn,
    required this.note,
  });

  final String form;
  final String lemma;
  final String pos;
  final String meaningEn;
  final String note;
}

/// Dictionary base form (e.g. `raffigurare`) with an example question.
@immutable
class GlossaryLemma {
  const GlossaryLemma({
    required this.lemma,
    required this.pos,
    required this.meaningEn,
    this.exampleIt,
  });

  final String lemma;
  final String pos;
  final String meaningEn;
  final String? exampleIt;
}

/// Multi-word expression such as `dare la precedenza`.
@immutable
class GlossaryPhrase {
  const GlossaryPhrase({
    required this.phrase,
    required this.meaningEn,
    required this.note,
  });

  final String phrase;
  final String meaningEn;
  final String note;
}

/// One tappable piece of a question sentence.
@immutable
class GlossaryToken {
  const GlossaryToken({
    required this.start,
    required this.end,
    required this.text,
    this.form,
    this.phrase,
    this.phraseStart,
    this.phraseEnd,
  });

  final int start;
  final int end;
  final String text;
  final GlossaryForm? form;
  final GlossaryPhrase? phrase;

  /// Character range of the whole phrase this word belongs to, if any.
  final int? phraseStart;
  final int? phraseEnd;

  bool get isWord => form != null;
}

/// Offline tap-a-word glossary for the 7,020 official questions, loaded from
/// `assets/official/glossary.json` (hand-written, English only for now).
class GlossaryRepository {
  GlossaryRepository._(this._forms, this._lemmas, this._phrases)
    : _maxPhraseWords = _phrases.keys.fold<int>(
        0,
        (m, p) => p.split(' ').length > m ? p.split(' ').length : m,
      );

  GlossaryRepository.empty() : this._(const {}, const {}, const {});

  static const assetKey = 'assets/official/glossary.json';

  final Map<String, GlossaryForm> _forms;
  final Map<String, GlossaryLemma> _lemmas;
  final Map<String, GlossaryPhrase> _phrases;
  final int _maxPhraseWords;

  static final _wordPattern = RegExp(r"[A-Za-zÀ-ÿ]+['’]|[A-Za-zÀ-ÿ]+");

  bool get isEmpty => _forms.isEmpty;
  Iterable<GlossaryLemma> get lemmas => _lemmas.values;

  /// Multi-word expressions ("dare la precedenza").
  Iterable<GlossaryPhrase> get phrases => _phrases.values;

  static String normalise(String raw) =>
      raw.toLowerCase().replaceAll('’', "'").trim();

  GlossaryForm? lookup(String word) => _forms[normalise(word)];
  GlossaryLemma? lemma(String lemma) => _lemmas[normalise(lemma)];
  GlossaryPhrase? phrase(String phrase) => _phrases[normalise(phrase)];

  /// All forms in the glossary that share [lemma] (for the details sheet).
  List<String> formsOf(String lemma) {
    final key = normalise(lemma);
    return [
      for (final f in _forms.values)
        if (f.lemma == key && f.form != key) f.form,
    ];
  }

  /// Splits [text] into word and non-word tokens; words get their glossary
  /// form and, when inside a known multi-word phrase, the phrase range.
  List<GlossaryToken> tokenize(String text) {
    final matches = _wordPattern.allMatches(text).toList();
    final words = [for (final m in matches) normalise(m.group(0)!)];

    // Longest-first phrase matching over the word sequence.
    final phraseAt = List<GlossaryPhrase?>.filled(matches.length, null);
    final phraseRange = List<(int, int)?>.filled(matches.length, null);
    var i = 0;
    while (i < matches.length) {
      var matched = 0;
      for (var n = _maxPhraseWords; n >= 2; n--) {
        if (i + n > matches.length) continue;
        final key = _joinWords(words.sublist(i, i + n));
        final p = _phrases[key];
        if (p != null) {
          final range = (matches[i].start, matches[i + n - 1].end);
          for (var k = i; k < i + n; k++) {
            phraseAt[k] = p;
            phraseRange[k] = range;
          }
          matched = n;
          break;
        }
      }
      i += matched == 0 ? 1 : matched;
    }

    final tokens = <GlossaryToken>[];
    var cursor = 0;
    for (var k = 0; k < matches.length; k++) {
      final m = matches[k];
      if (m.start > cursor) {
        tokens.add(
          GlossaryToken(
            start: cursor,
            end: m.start,
            text: text.substring(cursor, m.start),
          ),
        );
      }
      tokens.add(
        GlossaryToken(
          start: m.start,
          end: m.end,
          text: m.group(0)!,
          form: _forms[words[k]],
          phrase: phraseAt[k],
          phraseStart: phraseRange[k]?.$1,
          phraseEnd: phraseRange[k]?.$2,
        ),
      );
      cursor = m.end;
    }
    if (cursor < text.length) {
      tokens.add(
        GlossaryToken(
          start: cursor,
          end: text.length,
          text: text.substring(cursor),
        ),
      );
    }
    return tokens;
  }

  /// Phrases are stored with elided articles glued (`all' incrocio` → the
  /// tokenizer yields `all'` + `incrocio`), so join with single spaces.
  static String _joinWords(List<String> words) => words.join(' ');

  static Future<GlossaryRepository> load({AssetBundle? bundle}) async {
    try {
      final raw = await (bundle ?? rootBundle).loadString(assetKey);
      return fromJsonString(raw);
    } catch (_) {
      return GlossaryRepository.empty();
    }
  }

  static GlossaryRepository fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('glossary.json must be a JSON object');
    }
    final forms = <String, GlossaryForm>{};
    final rawForms = decoded['forms'];
    if (rawForms is Map) {
      for (final e in rawForms.entries) {
        final v = e.value;
        if (v is! List || v.length < 4) continue;
        final key = normalise(e.key.toString());
        forms[key] = GlossaryForm(
          form: key,
          lemma: normalise(v[0].toString()),
          pos: v[1].toString(),
          meaningEn: v[2].toString(),
          note: v[3].toString(),
        );
      }
    }
    final lemmas = <String, GlossaryLemma>{};
    final rawLemmas = decoded['lemmas'];
    if (rawLemmas is Map) {
      for (final e in rawLemmas.entries) {
        final v = e.value;
        if (v is! Map) continue;
        final key = normalise(e.key.toString());
        lemmas[key] = GlossaryLemma(
          lemma: key,
          pos: (v['pos'] ?? '').toString(),
          meaningEn: (v['en'] ?? '').toString(),
          exampleIt: v['ex'] as String?,
        );
      }
    }
    final phrases = <String, GlossaryPhrase>{};
    final rawPhrases = decoded['phrases'];
    if (rawPhrases is Map) {
      for (final e in rawPhrases.entries) {
        final v = e.value;
        if (v is! List || v.isEmpty) continue;
        final key = normalise(e.key.toString());
        phrases[key] = GlossaryPhrase(
          phrase: key,
          meaningEn: v[0].toString(),
          note: v.length > 1 ? v[1].toString() : '',
        );
      }
    }
    return GlossaryRepository._(
      Map.unmodifiable(forms),
      Map.unmodifiable(lemmas),
      Map.unmodifiable(phrases),
    );
  }
}
