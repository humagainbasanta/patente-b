/// Text normalisation for typed Italian answers (docs/LEARNING_ENGINE.md).
library;

// Dart has no built-in Unicode normaliser. Italian answers only need the
// vowels with grave, acute and circumflex accents, so NFC composition is
// limited to those pairs. Other text is left unchanged; this avoids a new
// dependency. Revisit if content needs wider Unicode coverage.
const _combining = {'̀': 'grave', '́': 'acute', '̂': 'circ'};
const _composed = {
  'a': {'grave': 'à', 'acute': 'á', 'circ': 'â'},
  'e': {'grave': 'è', 'acute': 'é', 'circ': 'ê'},
  'i': {'grave': 'ì', 'acute': 'í', 'circ': 'î'},
  'o': {'grave': 'ò', 'acute': 'ó', 'circ': 'ô'},
  'u': {'grave': 'ù', 'acute': 'ú', 'circ': 'û'},
  'A': {'grave': 'À', 'acute': 'Á', 'circ': 'Â'},
  'E': {'grave': 'È', 'acute': 'É', 'circ': 'Ê'},
  'I': {'grave': 'Ì', 'acute': 'Í', 'circ': 'Î'},
  'O': {'grave': 'Ò', 'acute': 'Ó', 'circ': 'Ô'},
  'U': {'grave': 'Ù', 'acute': 'Ú', 'circ': 'Û'},
};

final _apostrophes = RegExp('[’‘ʼ`´′]');
final _whitespace = RegExp(r'[\s   ]+');
final _terminalPunctuation = RegExp(r'[.!?;:]+$');

String _composeItalian(String s) {
  final out = StringBuffer();
  final chars = s.split('');
  for (var i = 0; i < chars.length; i++) {
    final c = chars[i];
    final next = i + 1 < chars.length ? _combining[chars[i + 1]] : null;
    final composed = next == null ? null : _composed[c]?[next];
    if (composed != null) {
      out.write(composed);
      i++;
    } else {
      out.write(c);
    }
  }
  return out.toString();
}

/// Normalises a typed answer: Italian NFC composition, apostrophe variants
/// to `'`, no space after an apostrophe, collapsed and trimmed whitespace,
/// terminal sentence punctuation removed, and lower case unless
/// [caseSensitive].
String normaliseItalian(String input, {bool caseSensitive = false}) {
  var s = _composeItalian(input)
      .replaceAll(_apostrophes, "'")
      .replaceAll(_whitespace, ' ')
      .trim()
      .replaceAll("' ", "'")
      .replaceAll(_terminalPunctuation, '')
      .trim();
  if (!caseSensitive) s = s.toLowerCase();
  return s;
}

const _plain = {
  'à': 'a', 'á': 'a', 'â': 'a', 'è': 'e', 'é': 'e', 'ê': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ò': 'o', 'ó': 'o', 'ô': 'o',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'À': 'A', 'Á': 'A', 'Â': 'A',
  'È': 'E', 'É': 'E', 'Ê': 'E', 'Ì': 'I', 'Í': 'I', 'Î': 'I',
  'Ò': 'O', 'Ó': 'O', 'Ô': 'O', 'Ù': 'U', 'Ú': 'U', 'Û': 'U',
};

/// Removes Italian vowel accents from already-normalised text.
String stripAccents(String s) => s.split('').map((c) => _plain[c] ?? c).join();
