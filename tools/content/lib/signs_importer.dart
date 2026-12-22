import 'dart:convert';
import 'dart:io';

import 'pack_builder.dart';

/// Valid road sign kinds per `docs/handoffs/SIG-001-signs-and-pictures.md`.
const validSignKinds = <String>{
  'warning',
  'priority',
  'prohibitory',
  'mandatory',
  'direction',
  'additional',
  'temporary',
  'markings',
  'lights',
  'agents',
  'road condition',
  'other',
};

const maxSignQuizIds = 30;
const maxSignAssetsBytes = 10 * 1024 * 1024; // 10 MB cap.

/// Canonical licence URLs (required especially for CC BY-SA attribution).
String licenseUrlFor(String license) {
  final lower = license.trim().toLowerCase();
  if (lower.contains('by-sa 4.0')) {
    return 'https://creativecommons.org/licenses/by-sa/4.0/';
  }
  if (lower.contains('by-sa 3.0')) {
    return 'https://creativecommons.org/licenses/by-sa/3.0/';
  }
  if (lower.contains('by-sa 2.5')) {
    return 'https://creativecommons.org/licenses/by-sa/2.5/';
  }
  if (lower.contains('by 4.0')) {
    return 'https://creativecommons.org/licenses/by/4.0/';
  }
  if (lower.contains('by 3.0')) {
    return 'https://creativecommons.org/licenses/by/3.0/';
  }
  if (lower.contains('cc0')) {
    return 'https://creativecommons.org/publicdomain/zero/1.0/';
  }
  if (lower.contains('public domain')) {
    return 'https://creativecommons.org/publicdomain/mark/1.0/';
  }
  return 'https://commons.wikimedia.org/wiki/Commons:Licensing';
}

/// Accent- and case-insensitive normalization for matching Italian sign names
/// against official Patente A/B exam question text.
String foldItalian(String input) {
  const accentMap = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
  };
  final sb = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    sb.write(accentMap[ch] ?? ch);
  }
  return sb
      .toString()
      .replaceAll(RegExp(r"['’`´]"), ' ')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Detects old/obsolete Italian traffic signs (e.g. 1959/1989 historic signs)
/// that must not be bundled in the active Patente B study list.
bool isOldSign(Map<String, Object?> raw) {
  final haystack = [
    raw['file']?.toString() ?? '',
    raw['title']?.toString() ?? '',
    raw['description']?.toString() ?? '',
  ].join(' ').toLowerCase();

  final oldYear = RegExp(r'\b(19[0-8]\d)\b');
  if (oldYear.hasMatch(haystack)) return true;

  final oldKeyword = RegExp(
    r'(\bold\b|_old\b|\(old\)|obsolet|abrogat|vecchi[oaie]|storic[oaie]|disused|former\s+sign)',
  );
  return oldKeyword.hasMatch(haystack);
}

/// Cleans Wikimedia Commons sign titles into readable Italian sign names, e.g.
/// `"Italian traffic signs - curva a destra.svg"` -> `"curva a destra"`,
/// `"Fig. 45a - Limitazione di velocità.svg"` -> `"Limitazione di velocità"`.
String cleanSignNameIt(String rawTitle) {
  var name = rawTitle.trim();
  // Strip common image extensions.
  name = name.replaceFirst(
    RegExp(r'\.(svg|png|jpe?g|gif|webp)$', caseSensitive: false),
    '',
  );
  // Replace underscores if present (some filenames use them).
  name = name.replaceAll('_', ' ');
  // Strip leading "Italian traffic signs - " or "Italian traffic sign - ".
  name = name.replaceFirst(
    RegExp(r'^Italian\s+traffic\s+signs?\s*[-–—:]\s*', caseSensitive: false),
    '',
  );
  // Strip leading "Fig. NNN[a-z]? - " / "Figura NNN - ".
  name = name.replaceFirst(
    RegExp(
      r'^Fig(?:ura)?\.?\s*\d+\s*[a-z]?\s*[-–—:]\s*',
      caseSensitive: false,
    ),
    '',
  );
  // Strip trailing parenthetical model codes like "(modello II 6-l)".
  name = name.replaceFirst(
    RegExp(r'\s*\((?:modello|figura|allineamento)[^)]*\)\s*$',
        caseSensitive: false),
    '',
  );
  return name.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Generates a stable, unique ASCII slug id for a road sign.
String makeSignId(String nameIt, String file, Set<String> usedIds) {
  final baseSlug = foldItalian(nameIt.isNotEmpty ? nameIt : file)
      .replaceAll(' ', '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final candidate = baseSlug.isEmpty
      ? 'sig_sign'
      : 'sig_${baseSlug.substring(0, baseSlug.length > 48 ? 48 : baseSlug.length)}';
  if (usedIds.add(candidate)) return candidate;
  var n = 2;
  while (!usedIds.add('${candidate}_$n')) {
    n++;
  }
  return '${candidate}_$n';
}

/// Parses `/Users/me/project/patente-source/db/signs/feedback.jsonl`.
/// The last line per `file` wins (`decision`: `approve`, `reject`, `clear`).
Set<String> parseSignFeedback(String jsonlContent) {
  final lastDecisionByFile = <String, String>{};
  for (final rawLine in const LineSplitter().convert(jsonlContent)) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final obj = jsonDecode(line) as Map<String, Object?>;
    final file = (obj['file'] as String?)?.trim();
    final decision = (obj['decision'] as String?)?.trim().toLowerCase();
    if (file == null || file.isEmpty || decision == null) continue;
    lastDecisionByFile[file] = decision;
  }
  return {
    for (final entry in lastDecisionByFile.entries)
      if (entry.value == 'approve') entry.key,
  };
}

/// Finds up to [maxCount] official A/B question IDs whose Italian text mentions
/// [nameIt] (accent- and case-insensitive).
List<int> matchSignQuizIds(
  String nameIt,
  List<Map<String, Object?>> officialQuestions, {
  int maxCount = maxSignQuizIds,
}) {
  final needle = foldItalian(nameIt);
  if (needle.length < 3) return const [];

  final matches = <int>[];
  for (final q in officialQuestions) {
    final id = q['id'];
    final text = q['text'];
    if (id is! int || text is! String) continue;
    final hay = foldItalian(text);
    if (_containsPhrase(hay, needle)) {
      matches.add(id);
    }
  }
  matches.sort();
  if (matches.length > maxCount) {
    return matches.sublist(0, maxCount);
  }
  return matches;
}

bool _containsPhrase(String haystack, String needle) {
  final paddedHay = ' $haystack ';
  final paddedNeedle = ' $needle ';
  return paddedHay.contains(paddedNeedle);
}

/// Curated EN/NE translations for standard Italian Patente B road signs.
const _signTranslations = <String, (String en, String ne)>{
  'curva a destra': ('Right bend ahead', 'अगाडि दायाँ मोड'),
  'curva a sinistra': ('Left bend ahead', 'अगाडि बायाँ मोड'),
  'doppia curva la prima a destra': (
    'Double bend, first to the right',
    'दोहोरो मोड, पहिले दायाँ'
  ),
  'doppia curva la prima a sinistra': (
    'Double bend, first to the left',
    'दोहोरो मोड, पहिले बायाँ'
  ),
  'strada deformata': ('Uneven road surface', 'असमान सडक सतह'),
  'dosso': ('Hump / blind crest', 'उकालो डाँडा / डोसो'),
  'cunetta': ('Dip in the road', 'सडकमा खाल्डो / कुनेत्ता'),
  'passaggio a livello con barriere': (
    'Level crossing with barriers',
    'बार भएको रेल्वे क्रसिङ'
  ),
  'passaggio a livello senza barriere': (
    'Level crossing without barriers',
    'बार नभएको रेल्वे क्रसिङ'
  ),
  'croce di sant andrea': (
    'Single-track level crossing (St. Andrew’s cross)',
    'एकल लाइन रेल्वे क्रसिङ'
  ),
  'attraversamento pedonale': ('Pedestrian crossing', 'पैदलयात्री क्रसिङ'),
  'attraversamento ciclabile': ('Cycle crossing', 'साइकल क्रसिङ'),
  'discesa pericolosa': ('Steep downhill slope', 'खतरनाक ओरालो'),
  'salita ripida': ('Steep uphill slope', 'ठाडो उकालो'),
  'strettoia simmetrica': (
    'Road narrows on both sides',
    'दुवैतर्फ साँघुरिने सडक'
  ),
  'strettoia asimmetrica a sinistra': (
    'Road narrows on the left',
    'बायाँतर्फ साँघुरिने सडक'
  ),
  'strettoia asimmetrica a destra': (
    'Road narrows on the right',
    'दायाँतर्फ साँघुरिने सडक'
  ),
  'ponte mobile': ('Swing or lifting bridge', 'चल्ने पुल'),
  'banchina pericolosa': (
    'Dangerous verge / soft shoulder',
    'खतरनाक सडक किनारा'
  ),
  'strada sdrucciolevole': ('Slippery road', 'चिप्लो सडक'),
  'bambini': ('Children / school zone', 'बालबालिका / विद्यालय क्षेत्र'),
  'animali domestici vaganti': ('Domestic animals crossing', 'घरपालुवा जनावर'),
  'animali selvatici vaganti': ('Wild animals crossing', 'जङ्गली जनावर'),
  'doppio senso di circolazione': (
    'Two-way traffic ahead',
    'अगाडि दुईतर्फी आवागमन'
  ),
  'rotatoria': ('Roundabout ahead', 'अगाडि गोलचक्कर'),
  'sbocco su molo o su argine': (
    'Quayside or river bank ahead',
    'नदी वा बन्दरगाह किनारा'
  ),
  'materiale instabile sulla strada': (
    'Loose chippings / gravel',
    'सडकमा खुकुलो गिट्टी'
  ),
  'caduta massi': ('Falling rocks', 'पहिरो / ढुङ्गा खस्ने क्षेत्र'),
  'semaforo': ('Traffic lights ahead', 'अगाडि ट्राफिक बत्ती'),
  'aeromobili': ('Low-flying aircraft', 'कम उचाइमा उड्ने विमान'),
  'forte vento laterale': ('Strong crosswind', 'तीव्र पार्श्व हावा'),
  'pericolo di incendio': ('Fire hazard zone', 'आगलागीको खतरा'),
  'altri pericoli': ('Other danger ahead', 'अन्य खतरा'),
  'lavori': ('Roadworks ahead', 'सडक मर्मत कार्य'),
  'dare precedenza': ('Give way / yield', 'प्राथमिकता दिनुहोस्'),
  'fermarsi e dare precedenza stop': (
    'Stop and give way (STOP)',
    'रोक्नुहोस् र प्राथमिकता दिनुहोस् (STOP)'
  ),
  'diritto di precedenza': ('Priority road', 'प्राथमिकता भएको सडक'),
  'fine del diritto di precedenza': (
    'End of priority road',
    'प्राथमिकता सडकको अन्त्य'
  ),
  'dare precedenza nei sensi unici alternati': (
    'Give way to oncoming traffic',
    'विपरीत सवारीलाई प्राथमिकता दिनुहोस्'
  ),
  'diritto di precedenza nei sensi unici alternati': (
    'Priority over oncoming traffic',
    'विपरीत सवारीमाथि प्राथमिकता'
  ),
  'divieto di transito': (
    'No vehicles / closed to traffic',
    'सवारी आवागमन निषेध'
  ),
  'senso vietato': ('No entry', 'प्रवेश निषेध'),
  'divieto di sorpasso': ('No overtaking', 'ओभरटेकिङ निषेध'),
  'divieto di sosta': ('No parking', 'पार्किङ निषेध'),
  'divieto di fermata': ('No stopping or parking', 'रोकाइ र पार्किङ निषेध'),
  'limite massimo di velocita': ('Maximum speed limit', 'अधिकतम गति सीमा'),
  'divieto di segnalazioni acustiche': (
    'No horn / acoustic signals',
    'हर्न बजाउन निषेध'
  ),
  'direzione obbligatoria diritto': (
    'Straight ahead only',
    'सिधा जानु अनिवार्य'
  ),
  'direzione obbligatoria a destra': (
    'Turn right only',
    'दायाँ मोडिनु अनिवार्य'
  ),
  'direzione obbligatoria a sinistra': (
    'Turn left only',
    'बायाँ मोडिनु अनिवार्य'
  ),
  'passaggio obbligatorio a destra': ('Keep right', 'दायाँबाट जानु अनिवार्य'),
  'passaggio obbligatorio a sinistra': ('Keep left', 'बायाँबाट जानु अनिवार्य'),
  'pista ciclabile': ('Cycle path', 'साइकल लेन'),
  'percorso pedonale': ('Pedestrian path', 'पैदल मार्ग'),
  'catene da neve obbligatorie': (
    'Snow chains mandatory',
    'हिउँको चेन अनिवार्य'
  ),
  'parcheggio': ('Parking area', 'पार्किङ क्षेत्र'),
  'senso unico parallelo': ('One-way street', 'एकतर्फी सडक'),
  'senso unico frontale': ('One-way road ahead', 'अगाडि एकतर्फी सडक'),
  'autostrada': ('Motorway', 'राजमार्ग'),
  'fine autostrada': ('End of motorway', 'राजमार्गको अन्त्य'),
  'ospedale': ('Hospital', 'अस्पताल'),
  'fermata autobus': ('Bus stop', 'बस बिसौनी'),
  'coda': ('Traffic queue ahead', 'अगाडि सवारी जाम'),
  'attraversamento binari': ('Railway tracks crossing', 'रेल्वे लिक क्रसिङ'),
};

(String en, String ne) translateSign(String nameIt, String kind) {
  final folded = foldItalian(nameIt);
  final direct = _signTranslations[folded];
  if (direct != null) return direct;

  // Prefix fallback for variants like "altri pericoli - provvisorio".
  for (final entry in _signTranslations.entries) {
    if (folded.startsWith('${entry.key} ')) {
      return entry.value;
    }
  }

  final kindEn = switch (kind) {
    'warning' => 'Warning sign',
    'priority' => 'Priority sign',
    'prohibitory' => 'Prohibitory sign',
    'mandatory' => 'Mandatory sign',
    'direction' => 'Direction / info sign',
    'additional' => 'Supplementary panel',
    'temporary' => 'Temporary / roadworks sign',
    'markings' => 'Road marking',
    'lights' => 'Traffic light signal',
    'agents' => 'Traffic officer signal',
    'road condition' => 'Road condition sign',
    _ => 'Italian road sign',
  };
  final kindNe = switch (kind) {
    'warning' => 'खतराको सङ्केत',
    'priority' => 'प्राथमिकताको सङ्केत',
    'prohibitory' => 'निषेधको सङ्केत',
    'mandatory' => 'अनिवार्य सङ्केत',
    'direction' => 'दिशा तथा सूचना सङ्केत',
    'additional' => 'थप सूचना पाटी',
    'temporary' => 'अस्थायी / मर्मत सङ्केत',
    'markings' => 'सडकको रेखाङ्कन',
    'lights' => 'ट्राफिक बत्ती सङ्केत',
    'agents' => 'ट्राफिक प्रहरी सङ्केत',
    'road condition' => 'सडक अवस्था सङ्केत',
    _ => 'इटालियन ट्राफिक सङ्केत',
  };
  return ('$kindEn: $nameIt', '$kindNe: $nameIt');
}

class SignImportResult {
  const SignImportResult({
    required this.approvedCount,
    required this.skippedOldCount,
    required this.skippedMissingPngCount,
    required this.totalAssetBytes,
    required this.signs,
  });

  final int approvedCount;
  final int skippedOldCount;
  final int skippedMissingPngCount;
  final int totalAssetBytes;
  final List<Map<String, Object?>> signs;
}

/// Runs the re-runnable SIG-001 importer:
/// 1. Reads `[signsDir]/signs.json` and `[feedbackPath]` (if present).
/// 2. Keeps only owner-approved, non-old signs whose PNG exists.
/// 3. Copies each PNG to `[repoRoot]/app/assets/signs/<file>` (optionally
///    resizing to 256 px via `sips -Z 256`).
/// 4. Writes `[repoRoot]/content/signs/signs.json`, syncs
///    `[repoRoot]/app/assets/signs/signs.json`, and updates `docs/content/SIGNS.md`.
SignImportResult importSigns({
  required String repoRoot,
  required String signsDir,
  required String feedbackPath,
  bool resizeWithSips = true,
  bool writeDocs = true,
}) {
  final signsMetaFile = File('$signsDir/signs.json');
  if (!signsMetaFile.existsSync()) {
    throw FileSystemException('Missing signs.json', signsMetaFile.path);
  }
  final rawList = (jsonDecode(signsMetaFile.readAsStringSync()) as List)
      .cast<Map<String, Object?>>();

  final feedbackFile = File(feedbackPath);
  final approvedFiles = feedbackFile.existsSync()
      ? parseSignFeedback(feedbackFile.readAsStringSync())
      : <String>{};

  final officialQuizFile = File('$repoRoot/content/official/quiz_ab.json');
  final officialQuestions = officialQuizFile.existsSync()
      ? ((jsonDecode(officialQuizFile.readAsStringSync())
              as Map<String, Object?>)['questions'] as List)
          .cast<Map<String, Object?>>()
      : const <Map<String, Object?>>[];

  final assetsDir = Directory('$repoRoot/app/assets/signs')
    ..createSync(recursive: true);

  final imported = <Map<String, Object?>>[];
  final usedIds = <String>{};
  final keptFiles = <String>{};
  var skippedOld = 0;
  var skippedMissingPng = 0;

  // Deterministic order by kind, then file name.
  final sortedRaw = List<Map<String, Object?>>.from(rawList)
    ..sort((a, b) {
      final byKind =
          (a['kind']?.toString() ?? '').compareTo(b['kind']?.toString() ?? '');
      if (byKind != 0) return byKind;
      return (a['file']?.toString() ?? '')
          .compareTo(b['file']?.toString() ?? '');
    });

  for (final raw in sortedRaw) {
    final file = (raw['file'] as String?)?.trim() ?? '';
    if (file.isEmpty || !approvedFiles.contains(file)) continue;

    if (isOldSign(raw)) {
      skippedOld++;
      continue;
    }

    final srcPng = File('$signsDir/png/$file');
    if (!srcPng.existsSync()) {
      skippedMissingPng++;
      continue;
    }

    final rawKind = (raw['kind'] as String?)?.trim().toLowerCase() ?? 'other';
    final kind = validSignKinds.contains(rawKind) ? rawKind : 'other';
    final rawTitle = (raw['title'] as String?)?.trim() ?? file;
    // Curated name and meanings in the source record win over the defaults.
    final curatedName = (raw['name_it'] as String?)?.trim() ?? '';
    final nameIt =
        curatedName.isNotEmpty ? curatedName : cleanSignNameIt(rawTitle);
    final effectiveNameIt = nameIt.isEmpty ? file : nameIt;
    final id = makeSignId(effectiveNameIt, file, usedIds);
    final (defaultEn, defaultNe) = translateSign(effectiveNameIt, kind);
    final curatedEn = (raw['meaning_en'] as String?)?.trim() ?? '';
    final curatedNe = (raw['meaning_ne'] as String?)?.trim() ?? '';
    final meaningEn = curatedEn.isNotEmpty ? curatedEn : defaultEn;
    final meaningNe = curatedNe.isNotEmpty ? curatedNe : defaultNe;

    final license = (raw['license'] as String?)?.trim() ?? '';
    final author =
        (raw['author'] as String?)?.replaceAll(RegExp(r'\s+'), ' ').trim() ??
            '';
    final source = (raw['source'] as String?)?.trim() ?? '';
    final quizIds = matchSignQuizIds(effectiveNameIt, officialQuestions);

    final dstPng = File('${assetsDir.path}/$file');
    srcPng.copySync(dstPng.path);
    if (resizeWithSips) {
      final res = Process.runSync('sips', ['-Z', '256', dstPng.path]);
      if (res.exitCode != 0) {
        throw ProcessException(
          'sips',
          ['-Z', '256', dstPng.path],
          '${res.stderr}',
          res.exitCode,
        );
      }
    }
    keptFiles.add(file);

    imported.add({
      'id': id,
      'file': file,
      'kind': kind,
      'name_it': effectiveNameIt,
      'meaning_en': meaningEn,
      'meaning_ne': meaningNe,
      'review': 'draft',
      'license': license,
      'license_url': licenseUrlFor(license),
      'author': author,
      'source': source,
      'quiz_ids': quizIds,
    });
  }

  // Remove stale PNGs that are no longer approved.
  var totalBytes = 0;
  for (final entity in assetsDir.listSync().whereType<File>()) {
    final name = entity.uri.pathSegments.last;
    if (name == 'signs.json' || name == '.gitkeep') continue;
    if (!keptFiles.contains(name)) {
      entity.deleteSync();
    } else {
      totalBytes += entity.lengthSync();
    }
  }

  final payload = <String, Object?>{
    'format': 1,
    'source': 'Wikimedia Commons (Italian road signs)',
    'signs': imported,
  };
  final encoded = '${const JsonEncoder.withIndent('  ').convert(payload)}\n';

  final contentSignsFile = File('$repoRoot/content/signs/signs.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(encoded);
  File('$repoRoot/app/assets/signs/signs.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(contentSignsFile.readAsStringSync());

  if (writeDocs) {
    File('$repoRoot/docs/content/SIGNS.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(renderSignsAttributionMarkdown(imported, totalBytes));
  }

  return SignImportResult(
    approvedCount: imported.length,
    skippedOldCount: skippedOld,
    skippedMissingPngCount: skippedMissingPng,
    totalAssetBytes: totalBytes,
    signs: imported,
  );
}

String renderSignsAttributionMarkdown(
  List<Map<String, Object?>> signs,
  int totalBytes,
) {
  final mb = (totalBytes / (1024 * 1024)).toStringAsFixed(2);
  final sb = StringBuffer()
    ..writeln(
        '# Italian Road Signs — Sources, Licences & Attribution (SIG-001)')
    ..writeln()
    ..writeln(
      'All road sign images bundled in Patente Italiano are real Italian road signs '
      'sourced from Wikimedia Commons (never AI-generated or redrawn). Only signs '
      'explicitly approved by the product owner in the local review queue are imported.',
    )
    ..writeln()
    ..writeln('## Re-running the importer')
    ..writeln()
    ..writeln('```bash')
    ..writeln('cd tools/content')
    ..writeln('dart run bin/import_signs.dart')
    ..writeln('```')
    ..writeln()
    ..writeln(
      'The importer reads `/Users/me/project/patente-assets/signs/signs.json` and '
      '`/Users/me/project/patente-source/db/signs/feedback.jsonl` (last decision per '
      'file wins), filters out obsolete/historic signs, resizes each PNG to 256 px '
      '(`sips -Z 256`), writes `content/signs/signs.json` and `app/assets/signs/`, '
      'and regenerates this attribution document.',
    )
    ..writeln()
    ..writeln('## Licences')
    ..writeln()
    ..writeln(
        '- **Public domain**: https://creativecommons.org/publicdomain/mark/1.0/')
    ..writeln(
        '- **CC0 1.0**: https://creativecommons.org/publicdomain/zero/1.0/')
    ..writeln('- **CC BY 3.0**: https://creativecommons.org/licenses/by/3.0/')
    ..writeln('- **CC BY 4.0**: https://creativecommons.org/licenses/by/4.0/')
    ..writeln(
        '- **CC BY-SA 3.0**: https://creativecommons.org/licenses/by-sa/3.0/')
    ..writeln(
        '- **CC BY-SA 4.0**: https://creativecommons.org/licenses/by-sa/4.0/')
    ..writeln()
    ..writeln('## Bundled signs (${signs.length} approved · $mb MB)')
    ..writeln();

  if (signs.isEmpty) {
    sb.writeln(
      '_No signs have been approved and imported yet. Once the owner approves signs '
      'in the local review queue, re-run `dart run bin/import_signs.dart` to bundle '
      'them and populate this attribution table._',
    );
  } else {
    sb
      ..writeln('| Sign (IT) | Kind | Author | Licence | Source |')
      ..writeln('|---|---|---|---|---|');
    for (final s in signs) {
      final name = (s['name_it'] as String).replaceAll('|', r'\|');
      final kind = s['kind'] as String;
      final author = (s['author'] as String).replaceAll('|', r'\|');
      final license = s['license'] as String;
      final licenseUrl = s['license_url'] as String? ?? licenseUrlFor(license);
      final source = s['source'] as String;
      sb.writeln(
        '| $name | `$kind` | $author | [$license]($licenseUrl) | [Commons]($source) |',
      );
    }
  }
  return sb.toString();
}

/// Validates pure signs metadata against [availableAssets] and [officialQuestionIds].
ValidationReport validateSignsData({
  required Map<String, Object?> signsDoc,
  required Set<String> availableAssets,
  Set<int>? officialQuestionIds,
  int totalAssetBytes = 0,
}) {
  final r = ValidationReport();
  final rawSigns = signsDoc['signs'];
  if (rawSigns is! List) {
    r.errors.add('signs: missing signs list');
    return r;
  }

  final seenIds = <String>{};
  for (var i = 0; i < rawSigns.length; i++) {
    final s = rawSigns[i];
    if (s is! Map<String, Object?>) {
      r.errors.add('signs[$i]: must be an object');
      continue;
    }
    final id = (s['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) {
      r.errors.add('signs[$i]: missing id');
    } else if (!seenIds.add(id)) {
      r.errors.add('signs[$i]: duplicate id "$id"');
    }
    final at = 'signs ${id.isEmpty ? "#$i" : id}';

    final nameIt = (s['name_it'] as String?)?.trim() ?? '';
    if (nameIt.isEmpty) r.errors.add('$at: name_it must not be empty');

    final kind = (s['kind'] as String?)?.trim() ?? '';
    if (!validSignKinds.contains(kind)) {
      r.errors.add('$at: invalid kind "$kind"');
    }

    final file = (s['file'] as String?)?.trim() ?? '';
    if (file.isEmpty) {
      r.errors.add('$at: missing file');
    } else if (!availableAssets.contains(file)) {
      r.errors.add('$at: missing asset app/assets/signs/$file');
    }

    final license = (s['license'] as String?)?.trim() ?? '';
    if (license.isEmpty) r.errors.add('$at: missing license');

    final author = (s['author'] as String?)?.trim() ?? '';
    if (author.isEmpty) r.errors.add('$at: missing author');

    final source = (s['source'] as String?)?.trim() ?? '';
    if (source.isEmpty) r.errors.add('$at: missing source');

    final quizIds = s['quiz_ids'];
    if (quizIds is! List) {
      r.errors.add('$at: quiz_ids must be a list');
    } else {
      if (quizIds.length > maxSignQuizIds) {
        r.errors.add('$at: quiz_ids exceeds cap of $maxSignQuizIds');
      }
      for (final qid in quizIds) {
        if (qid is! int) {
          r.errors.add('$at: non-int quiz_id "$qid"');
        } else if (officialQuestionIds != null &&
            !officialQuestionIds.contains(qid)) {
          r.errors.add('$at: unknown official quiz_id $qid');
        }
      }
    }

    if (s['review'] == 'draft') {
      r.warnings.add('$at: review draft');
    }
  }

  if (totalAssetBytes > maxSignAssetsBytes) {
    r.errors.add(
      'signs: total asset size ${(totalAssetBytes / (1024 * 1024)).toStringAsFixed(2)} MB '
      'exceeds 10 MB cap',
    );
  }
  return r;
}

/// Validates `content/signs/signs.json`, all referenced files in
/// `app/assets/signs/`, and byte-identity of `app/assets/signs/signs.json`.
ValidationReport validateSigns(
  String repoRoot, {
  bool checkBundledCopies = true,
}) {
  final r = ValidationReport();
  final srcFile = File('$repoRoot/content/signs/signs.json');
  final assetsDir = Directory('$repoRoot/app/assets/signs');
  if (!srcFile.existsSync()) {
    r.errors.add('signs: missing content/signs/signs.json');
    return r;
  }

  final signsDoc =
      jsonDecode(srcFile.readAsStringSync()) as Map<String, Object?>;
  final availableAssets = <String>{};
  var totalBytes = 0;
  if (assetsDir.existsSync()) {
    for (final f in assetsDir.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name == 'signs.json' || name == '.gitkeep') continue;
      availableAssets.add(name);
      totalBytes += f.lengthSync();
    }
  }

  Set<int>? officialIds;
  final quizFile = File('$repoRoot/content/official/quiz_ab.json');
  if (quizFile.existsSync()) {
    final quiz =
        jsonDecode(quizFile.readAsStringSync()) as Map<String, Object?>;
    final qs = (quiz['questions'] as List?) ?? const [];
    officialIds = {
      for (final q in qs.whereType<Map<String, Object?>>())
        if (q['id'] is int) q['id']! as int,
    };
  }

  final dataReport = validateSignsData(
    signsDoc: signsDoc,
    availableAssets: availableAssets,
    officialQuestionIds: officialIds,
    totalAssetBytes: totalBytes,
  );
  r.errors.addAll(dataReport.errors);
  r.warnings.addAll(dataReport.warnings);

  if (checkBundledCopies) {
    final dstFile = File('$repoRoot/app/assets/signs/signs.json');
    if (!dstFile.existsSync()) {
      r.errors.add('signs: missing bundled app/assets/signs/signs.json');
    } else if (!_bytesEqual(
        srcFile.readAsBytesSync(), dstFile.readAsBytesSync())) {
      r.errors.add(
        'signs: app/assets/signs/signs.json differs from content/signs/signs.json',
      );
    }
  }
  return r;
}

bool _bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void syncSignsAssets(String repoRoot) {
  final src = File('$repoRoot/content/signs/signs.json');
  if (!src.existsSync()) return;
  File('$repoRoot/app/assets/signs/signs.json')
    ..createSync(recursive: true)
    ..writeAsBytesSync(src.readAsBytesSync());
}
