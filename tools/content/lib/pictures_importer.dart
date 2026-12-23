import 'dart:convert';
import 'dart:io';

import 'pack_builder.dart';
import 'sha256.dart';
import 'signs_importer.dart';

/// Per-file size budget for bundled vocabulary word pictures (150 KB).
const wordPictureMaxFileBytes = 150 * 1024;

/// Total size budget for all bundled vocabulary word pictures (40 MB).
const wordPicturesMaxTotalBytes = 40 * 1024 * 1024;

/// Strips a leading Italian definite or indefinite article (`il `, `lo `, `la `,
/// `l'`, `i `, `gli `, `le `, `un `, `uno `, `una `, `un'`) and normalizes
/// whitespace/case for lemma matching.
String normalizeLemmaKey(String raw) {
  var s = raw.trim().toLowerCase();
  s = s.replaceFirst(
    RegExp(
        r"^(?:l['’]|un['’]|gli\s+|uno\s+|una\s+|il\s+|lo\s+|la\s+|le\s+|un\s+|i\s+)"),
    '',
  );
  return s.trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Parses `feedback.jsonl` and `prompt_overrides.json` to find approved picture
/// IDs for each picture's current round (round 0 if absent from overrides).
Set<String> parseApprovedPictureIds({
  required String feedbackJsonl,
  required Map<String, Object?> promptOverrides,
}) {
  final currentRoundById = <String, int>{};
  for (final entry in promptOverrides.entries) {
    final val = entry.value;
    if (val is Map && val['round'] is int) {
      currentRoundById[entry.key] = val['round'] as int;
    }
  }

  final lastDecisionByIdRound = <(String, int), String>{};
  for (final rawLine in const LineSplitter().convert(feedbackJsonl)) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final obj = jsonDecode(line) as Map<String, Object?>;
    final id = (obj['id'] as String?)?.trim();
    final round = obj['round'] is int ? obj['round']! as int : 0;
    final decision = (obj['decision'] as String?)?.trim().toLowerCase();
    if (id == null || id.isEmpty || decision == null) continue;
    lastDecisionByIdRound[(id, round)] = decision;
  }

  final allIds = {
    for (final key in lastDecisionByIdRound.keys) key.$1,
  };
  return {
    for (final id in allIds)
      if (lastDecisionByIdRound[(id, currentRoundById[id] ?? 0)] == 'approve')
        id,
  };
}

class PictureMatchRecord {
  const PictureMatchRecord({
    required this.imageId,
    required this.conceptId,
    required this.lemma,
    required this.meaningEn,
    required this.assetFile,
  });

  final String imageId;
  final String conceptId;
  final String lemma;
  final String meaningEn;
  final String assetFile;
}

class UnmatchedPictureRecord {
  const UnmatchedPictureRecord({
    required this.imageId,
    required this.lemma,
    required this.pos,
    required this.meaningEn,
    required this.file,
  });

  final String imageId;
  final String lemma;
  final String pos;
  final String meaningEn;
  final String file;
}

class PictureImportResult {
  const PictureImportResult({
    required this.matched,
    required this.unmatched,
    required this.missingSourceFiles,
    required this.totalAssetBytes,
  });

  final List<PictureMatchRecord> matched;
  final List<UnmatchedPictureRecord> unmatched;
  final List<String> missingSourceFiles;
  final int totalAssetBytes;
}

/// Re-runnable IMG-002 / IMG-003 importer:
/// 1. Reads approved generated word pictures for their current round.
/// 2. Matches each approved picture to an existing concept in
///    `content/seed/vocabulary.json` by lemma (ignoring a leading article).
/// 3. Converts & resizes matched source images to 512 px JPEG (quality 80) into
///    `content/media/words/` and `app/assets/media/words/`.
/// 4. Updates `content/media/manifest.json`, sets `"image"` on matched concepts
///    in `content/seed/vocabulary.json`, removes stale files (including old
///    PNGs), and writes `docs/content/PICTURES.md`.
PictureImportResult importPictures({
  required String repoRoot,
  required String generatedDir,
  required String imageListPath,
  required String feedbackPath,
  required String promptOverridesPath,
  bool resizeWithSips = true,
  bool writeDocs = true,
}) {
  final imageListDoc = jsonDecode(File(imageListPath).readAsStringSync())
      as Map<String, Object?>;
  final rawImages = ((imageListDoc['images'] as List?) ?? const [])
      .cast<Map<String, Object?>>();

  final feedbackFile = File(feedbackPath);
  final feedbackContent =
      feedbackFile.existsSync() ? feedbackFile.readAsStringSync() : '';
  final overridesFile = File(promptOverridesPath);
  final overridesDoc = overridesFile.existsSync()
      ? (jsonDecode(overridesFile.readAsStringSync()) as Map<String, Object?>)
      : const <String, Object?>{};

  final approvedIds = parseApprovedPictureIds(
    feedbackJsonl: feedbackContent,
    promptOverrides: overridesDoc,
  );

  final vocabFile = File('$repoRoot/content/seed/vocabulary.json');
  final vocab = (jsonDecode(vocabFile.readAsStringSync()) as List)
      .cast<Map<String, Object?>>();

  // Index existing concepts by exact normalized lemma (and accent-folded fallback).
  final conceptByLemma = <String, Map<String, Object?>>{};
  final conceptByFoldedLemma = <String, Map<String, Object?>>{};
  for (final c in vocab) {
    final lemma = c['lemma_it'] as String? ?? '';
    final key = normalizeLemmaKey(lemma);
    conceptByLemma.putIfAbsent(key, () => c);
    conceptByFoldedLemma.putIfAbsent(foldItalian(key), () => c);
  }

  final manifestFile = File('$repoRoot/content/media/manifest.json');
  final manifestDoc =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, Object?>;
  final existingManifestImages = ((manifestDoc['images'] as List?) ?? const [])
      .cast<Map<String, Object?>>();
  // Preserve all non-words entries (e.g. Lesson 1 media/lesson1/*.webp).
  final preservedImages = existingManifestImages
      .where((m) => !(m['file'] as String? ?? '').startsWith('media/words/'))
      .toList();

  final contentWordsDir = Directory('$repoRoot/content/media/words')
    ..createSync(recursive: true);
  final appWordsDir = Directory('$repoRoot/app/assets/media/words')
    ..createSync(recursive: true);

  final matched = <PictureMatchRecord>[];
  final unmatched = <UnmatchedPictureRecord>[];
  final missingSourceFiles = <String>[];
  final importedManifestEntries = <Map<String, Object?>>[];
  final keptFilenames = <String>{};
  final assignedImageByConceptId = <String, String>{};

  // Deterministic order by image id.
  final sortedRaw = List<Map<String, Object?>>.from(rawImages)
    ..sort((a, b) =>
        (a['id']?.toString() ?? '').compareTo(b['id']?.toString() ?? ''));

  // One picture per concept: when several approved pictures match the same
  // concept, keep the one the concept already declares in `image`, else the
  // first by image id. The others stay listed as unmatched.
  final winnerByConceptId = <String, String>{};
  for (final raw in sortedRaw) {
    final id = (raw['id'] as String?)?.trim() ?? '';
    if (id.isEmpty || !approvedIds.contains(id)) continue;
    final srcName = (raw['file'] as String?)?.trim() ?? '$id.png';
    if (!File('$generatedDir/$srcName').existsSync()) continue;
    final key = normalizeLemmaKey((raw['lemma'] as String?)?.trim() ?? '');
    final concept =
        conceptByLemma[key] ?? conceptByFoldedLemma[foldItalian(key)];
    if (concept == null) continue;
    final cid = concept['id'] as String;
    final declared = concept['image'] as String?;
    if (declared == id || !winnerByConceptId.containsKey(cid)) {
      winnerByConceptId[cid] = id;
    }
  }

  for (final raw in sortedRaw) {
    final id = (raw['id'] as String?)?.trim() ?? '';
    if (id.isEmpty || !approvedIds.contains(id)) continue;

    final lemma = (raw['lemma'] as String?)?.trim() ?? '';
    final pos = (raw['pos'] as String?)?.trim() ?? '';
    final meaningEn = (raw['meaning_en'] as String?)?.trim() ?? '';
    final srcName = (raw['file'] as String?)?.trim() ?? '$id.png';

    final srcFile = File('$generatedDir/$srcName');
    if (!srcFile.existsSync()) {
      missingSourceFiles.add(srcName);
      continue;
    }

    final normKey = normalizeLemmaKey(lemma);
    final concept =
        conceptByLemma[normKey] ?? conceptByFoldedLemma[foldItalian(normKey)];
    if (concept == null) {
      unmatched.add(
        UnmatchedPictureRecord(
          imageId: id,
          lemma: lemma,
          pos: pos,
          meaningEn: meaningEn,
          file: srcName,
        ),
      );
      continue;
    }

    final conceptId = concept['id'] as String;
    if (winnerByConceptId[conceptId] != id) {
      unmatched.add(
        UnmatchedPictureRecord(
          imageId: id,
          lemma: lemma,
          pos: pos,
          meaningEn: meaningEn,
          file: srcName,
        ),
      );
      continue;
    }
    final outFileName = '$id.jpg';
    final contentDst = File('${contentWordsDir.path}/$outFileName');
    final appDst = File('${appWordsDir.path}/$outFileName');

    if (resizeWithSips) {
      final sipsArgs = [
        '-s',
        'format',
        'jpeg',
        '-s',
        'formatOptions',
        '80',
        '-Z',
        '512',
        srcFile.path,
        '--out',
        contentDst.path,
      ];
      final res = Process.runSync('sips', sipsArgs);
      if (res.exitCode != 0) {
        throw ProcessException(
          'sips',
          sipsArgs,
          '${res.stderr}',
          res.exitCode,
        );
      }
    } else {
      srcFile.copySync(contentDst.path);
    }
    final resizedBytes = contentDst.readAsBytesSync();
    appDst.writeAsBytesSync(resizedBytes);
    final digest = sha256Hex(resizedBytes);

    final article = (concept['article_it'] as String?)?.trim() ?? '';
    final displayIt = article.isEmpty
        ? (concept['lemma_it'] as String)
        : (article.endsWith("'") || article.endsWith('’')
            ? '$article${concept['lemma_it']}'
            : '$article ${concept['lemma_it']}');
    final conceptMeaningEn = (concept['meaning_en'] as String?) ?? meaningEn;
    final conceptMeaningNe = (concept['meaning_ne'] as String?)?.trim();

    importedManifestEntries.add({
      'id': id,
      'concept_id': conceptId,
      'kind': 'illustration',
      'file': 'media/words/$outFileName',
      'mime': 'image/jpeg',
      'width': 512,
      'height': 512,
      'sha256': digest,
      'alt_text': {
        'it': 'Illustrazione: $displayIt.',
        'en': 'Illustration of $conceptMeaningEn ($displayIt).',
        'ne': (conceptMeaningNe != null && conceptMeaningNe.isNotEmpty)
            ? '$conceptMeaningNe को चित्र ($displayIt)।'
            : null,
      },
      'origin': 'ai_generated',
      'generator': 'FLUX.2 klein 4B (Apache-2.0, locally generated)',
      'generated_at': '2026-12-22',
      'brief': 'patente-source/db/images/image_list.json (outside repo)',
      'license':
          'Apache-2.0 model (FLUX.2 klein 4B), locally generated; owner-approved',
      'review_status': 'approved',
      'reviewer': 'owner',
      'notes':
          'Original flat vector illustration of vocabulary word; not a traffic sign.',
    });

    keptFilenames.add(outFileName);
    assignedImageByConceptId[conceptId] = id;
    matched.add(
      PictureMatchRecord(
        imageId: id,
        conceptId: conceptId,
        lemma: lemma,
        meaningEn: conceptMeaningEn,
        assetFile: 'app/assets/media/words/$outFileName',
      ),
    );
  }

  // Update vocabulary.json: set `image` on matched concepts; clear any stale
  // `media/words` image id that is no longer approved.
  final existingNonWordIds = {
    for (final m in preservedImages) m['id'] as String,
  };
  for (final c in vocab) {
    final cid = c['id'] as String;
    if (assignedImageByConceptId.containsKey(cid)) {
      c['image'] = assignedImageByConceptId[cid];
    } else if (c['image'] != null && !existingNonWordIds.contains(c['image'])) {
      c.remove('image');
    }
  }

  // Clean stale files (including old PNGs) from both words directories.
  var totalBytes = 0;
  for (final dir in [contentWordsDir, appWordsDir]) {
    for (final f in dir.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name == '.gitkeep') continue;
      if (!keptFilenames.contains(name)) {
        f.deleteSync();
      } else if (dir == appWordsDir) {
        totalBytes += f.lengthSync();
      }
    }
  }

  vocabFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(vocab)}\n',
  );
  manifestFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
          'images': [...preservedImages, ...importedManifestEntries],
        })}\n',
  );

  if (writeDocs) {
    File('$repoRoot/docs/content/PICTURES.md')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        renderPicturesDocsMarkdown(
          matched: matched,
          unmatched: unmatched,
          totalAssetBytes: totalBytes,
        ),
      );
  }

  return PictureImportResult(
    matched: matched,
    unmatched: unmatched,
    missingSourceFiles: missingSourceFiles,
    totalAssetBytes: totalBytes,
  );
}

String renderPicturesDocsMarkdown({
  required List<PictureMatchRecord> matched,
  required List<UnmatchedPictureRecord> unmatched,
  required int totalAssetBytes,
}) {
  final mb = (totalAssetBytes / (1024 * 1024)).toStringAsFixed(2);
  final sb = StringBuffer()
    ..writeln('# Vocabulary Word Pictures — Model, Licence & Import (IMG-002)')
    ..writeln()
    ..writeln(
      'Vocabulary illustrations under `app/assets/media/words/` are original '
      'flat vector-style illustrations of general road and driving vocabulary '
      '(never traffic signs).',
    )
    ..writeln()
    ..writeln('## Generator & Licence')
    ..writeln()
    ..writeln(
        '- **Model**: FLUX.2 klein 4B (running locally on the owner’s Mac)')
    ..writeln(
      '- **Licence**: Apache-2.0 model, locally generated original artwork; '
      'each bundled image was individually reviewed and approved by the product owner.',
    )
    ..writeln(
      '- **Format & dimensions**: Resized to 512 px JPEG at quality 80 '
      '(`sips -s format jpeg -s formatOptions 80 -Z 512`).',
    )
    ..writeln(
      '- **Policy**: Traffic signs are never AI-generated; real road signs come '
      'exclusively from Wikimedia Commons (see `docs/content/SIGNS.md`).',
    )
    ..writeln()
    ..writeln('## Re-running the importer')
    ..writeln()
    ..writeln('```bash')
    ..writeln('cd tools/content')
    ..writeln('dart run bin/import_pictures.dart')
    ..writeln('dart run bin/build_pack.dart')
    ..writeln('```')
    ..writeln()
    ..writeln(
        '## Bundled vocabulary pictures (${matched.length} matched · $mb MB)')
    ..writeln()
    ..writeln('| Concept ID | Image ID | Lemma (IT) | Meaning (EN) | Asset |')
    ..writeln('|---|---|---|---|---|');
  for (final m in matched) {
    sb.writeln(
      '| `${m.conceptId}` | `${m.imageId}` | ${m.lemma} | ${m.meaningEn} | `${m.assetFile}` |',
    );
  }
  if (unmatched.isNotEmpty) {
    sb
      ..writeln()
      ..writeln(
        '## Approved pictures waiting for future lessons (${unmatched.length} unmatched)',
      )
      ..writeln()
      ..writeln('| Image ID | Lemma (IT) | POS | Meaning (EN) |')
      ..writeln('|---|---|---|---|');
    for (final u in unmatched) {
      sb.writeln('| `${u.imageId}` | ${u.lemma} | ${u.pos} | ${u.meaningEn} |');
    }
  }
  return sb.toString();
}

/// Validates per-file and total byte budgets for vocabulary word pictures.
ValidationReport validateWordPictureSizes(
  Map<String, int> bytesByFile, {
  int maxFileBytes = wordPictureMaxFileBytes,
  int maxTotalBytes = wordPicturesMaxTotalBytes,
}) {
  final r = ValidationReport();
  var totalBytes = 0;
  final sortedFiles = bytesByFile.keys.toList()..sort();
  for (final name in sortedFiles) {
    final size = bytesByFile[name]!;
    totalBytes += size;
    if (size > maxFileBytes) {
      final kb = (size / 1024).toStringAsFixed(1);
      final limitKb = (maxFileBytes / 1024).toStringAsFixed(0);
      r.errors.add(
        'word_pictures: $name is $kb KB (exceeds $limitKb KB per-file limit)',
      );
    }
  }
  if (totalBytes > maxTotalBytes) {
    final mb = (totalBytes / (1024 * 1024)).toStringAsFixed(2);
    final limitMb = (maxTotalBytes / (1024 * 1024)).toStringAsFixed(0);
    r.errors.add(
      'word_pictures: total size is $mb MB (exceeds $limitMb MB total limit)',
    );
  }
  return r;
}

/// Validates bundled vocabulary word pictures under `content/media/words/` and
/// `app/assets/media/words/`:
/// - every manifest `media/words/*` entry exists and matches its SHA-256;
/// - no stale unreferenced files (such as old PNGs) linger in either folder;
/// - every picture is <= [maxFileBytes] (150 KB) and total size is <=
///   [maxTotalBytes] (40 MB).
ValidationReport validateWordPictures(
  String repoRoot, {
  bool checkBundledCopies = true,
  int maxFileBytes = wordPictureMaxFileBytes,
  int maxTotalBytes = wordPicturesMaxTotalBytes,
}) {
  final r = ValidationReport();
  final manifestFile = File('$repoRoot/content/media/manifest.json');
  if (!manifestFile.existsSync()) {
    r.errors.add('word_pictures: missing content/media/manifest.json');
    return r;
  }

  final manifestDoc =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, Object?>;
  final wordEntries = ((manifestDoc['images'] as List?) ?? const [])
      .cast<Map<String, Object?>>()
      .where((m) => (m['file'] as String? ?? '').startsWith('media/words/'))
      .toList();

  final expectedNames = <String>{};
  final contentSizes = <String, int>{};
  final bundledSizes = <String, int>{};

  for (final entry in wordEntries) {
    final rel = entry['file'] as String;
    final name = rel.substring('media/words/'.length);
    expectedNames.add(name);
    final expectedSha = entry['sha256'] as String?;

    final contentFile = File('$repoRoot/content/$rel');
    if (!contentFile.existsSync()) {
      r.errors.add('word_pictures: missing content/$rel');
    } else {
      final bytes = contentFile.readAsBytesSync();
      contentSizes[name] = bytes.length;
      if (expectedSha != null && sha256Hex(bytes) != expectedSha) {
        r.errors.add('word_pictures: content/$rel sha256 mismatch');
      }
    }

    if (checkBundledCopies) {
      final appFile = File('$repoRoot/app/assets/$rel');
      if (!appFile.existsSync()) {
        r.errors.add('word_pictures: missing bundled app/assets/$rel');
      } else {
        final bytes = appFile.readAsBytesSync();
        bundledSizes[name] = bytes.length;
        if (expectedSha != null && sha256Hex(bytes) != expectedSha) {
          r.errors.add('word_pictures: app/assets/$rel sha256 mismatch');
        }
      }
    }
  }

  // Detect any leftover/unreferenced files (e.g. old PNGs) and include them in
  // size checks.
  final contentDir = Directory('$repoRoot/content/media/words');
  if (contentDir.existsSync()) {
    for (final f in contentDir.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (name == '.gitkeep') continue;
      if (!expectedNames.contains(name)) {
        r.errors.add(
          'word_pictures: unreferenced file content/media/words/$name',
        );
        contentSizes[name] = f.lengthSync();
      }
    }
  }

  if (checkBundledCopies) {
    final appDir = Directory('$repoRoot/app/assets/media/words');
    if (appDir.existsSync()) {
      for (final f in appDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name == '.gitkeep') continue;
        if (!expectedNames.contains(name)) {
          r.errors.add(
            'word_pictures: unreferenced file app/assets/media/words/$name',
          );
          bundledSizes[name] = f.lengthSync();
        }
      }
    }
  }

  final sizeReport = validateWordPictureSizes(
    checkBundledCopies && bundledSizes.isNotEmpty ? bundledSizes : contentSizes,
    maxFileBytes: maxFileBytes,
    maxTotalBytes: maxTotalBytes,
  );
  r.errors.addAll(sizeReport.errors);
  r.warnings.addAll(sizeReport.warnings);
  return r;
}
