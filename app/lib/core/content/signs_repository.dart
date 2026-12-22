import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Display metadata for each Italian road sign category (`SIG-001`).
@immutable
class SignKindMeta {
  const SignKindMeta({
    required this.kind,
    required this.titleIt,
    required this.titleEn,
    required this.titleNe,
  });

  final String kind;
  final String titleIt;
  final String titleEn;
  final String titleNe;

  String subtitle(String supportLocaleCode) => switch (supportLocaleCode) {
    'ne' => titleNe,
    'it' => titleIt,
    _ => titleEn,
  };
}

/// Ordered Ministry-aligned road sign groups for the Signs screen grid.
const signKindCatalog = <SignKindMeta>[
  SignKindMeta(
    kind: 'warning',
    titleIt: 'Pericolo',
    titleEn: 'Warning signs',
    titleNe: 'खतराका सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'priority',
    titleIt: 'Precedenza',
    titleEn: 'Priority signs',
    titleNe: 'प्राथमिकताका सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'prohibitory',
    titleIt: 'Divieto',
    titleEn: 'Prohibitory signs',
    titleNe: 'निषेधका सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'mandatory',
    titleIt: 'Obbligo',
    titleEn: 'Mandatory signs',
    titleNe: 'अनिवार्य सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'direction',
    titleIt: 'Indicazione',
    titleEn: 'Direction & information signs',
    titleNe: 'दिशा तथा सूचना सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'additional',
    titleIt: 'Pannelli integrativi',
    titleEn: 'Supplementary panels',
    titleNe: 'थप सूचना पाटीहरू',
  ),
  SignKindMeta(
    kind: 'temporary',
    titleIt: 'Lavori',
    titleEn: 'Roadworks & temporary signs',
    titleNe: 'सडक मर्मत र अस्थायी सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'markings',
    titleIt: 'Segnaletica orizzontale',
    titleEn: 'Road markings',
    titleNe: 'सडकको रेखाङ्कन',
  ),
  SignKindMeta(
    kind: 'lights',
    titleIt: 'Semafori',
    titleEn: 'Traffic lights',
    titleNe: 'ट्राफिक बत्तीहरू',
  ),
  SignKindMeta(
    kind: 'agents',
    titleIt: 'Agenti',
    titleEn: 'Traffic officers',
    titleNe: 'ट्राफिक प्रहरीका सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'road condition',
    titleIt: 'Condizioni della strada',
    titleEn: 'Road condition signs',
    titleNe: 'सडक अवस्था सङ्केतहरू',
  ),
  SignKindMeta(
    kind: 'other',
    titleIt: 'Altri segnali',
    titleEn: 'Other signs',
    titleNe: 'अन्य सङ्केतहरू',
  ),
];

SignKindMeta signKindMetaFor(String kind) {
  for (final meta in signKindCatalog) {
    if (meta.kind == kind) return meta;
  }
  return signKindCatalog.last;
}

/// Maps one of the 9 official Ministry sign chapters (`AG-009`/`AG-010`) to the
/// corresponding road sign kind when opening Signs from Exam chapter practice.
String? signKindForOfficialChapter(String chapterId) => switch (chapterId) {
  'ch_01_pericolo' => 'warning',
  'ch_02_divieto' => 'prohibitory',
  'ch_03_obbligo' => 'mandatory',
  'ch_04_precedenza' => 'priority',
  'ch_05_indicazione' => 'direction',
  'ch_06_complementari' => 'temporary',
  'ch_07_pannelli' => 'additional',
  'ch_08_orizzontale' => 'markings',
  'ch_09_semafori' => 'lights',
  _ => null,
};

/// A single owner-approved real Italian road sign sourced from Wikimedia Commons.
@immutable
class RoadSign {
  const RoadSign({
    required this.id,
    required this.file,
    required this.kind,
    required this.nameIt,
    required this.meaningEn,
    required this.meaningNe,
    required this.review,
    required this.license,
    required this.licenseUrl,
    required this.author,
    required this.source,
    required this.quizIds,
    this.officialRef,
    this.assetPathOverride,
  });

  final String id;
  final String file;
  final String kind;
  final String nameIt;
  final String meaningEn;
  final String meaningNe;
  final String review;
  final String license;
  final String licenseUrl;
  final String author;
  final String source;
  final List<int> quizIds;
  final String? officialRef;
  final String? assetPathOverride;

  String get assetPath => assetPathOverride ?? 'assets/signs/$file';
  String get cardId => SignsRepository.cardIdForSign(id);
  bool get isDraft => review != 'approved' && review != 'published';

  String meaning(String supportLocaleCode) => switch (supportLocaleCode) {
    'ne' => meaningNe.isNotEmpty ? meaningNe : meaningEn,
    'it' => nameIt,
    _ => meaningEn,
  };
}

/// Immutable in-memory repository of bundled owner-approved Italian road signs.
class SignsRepository {
  SignsRepository._(this._signsById, this._signsByKind, this._signByQuizId);

  static const assetKey = 'assets/signs/signs.json';
  static const cardIdPrefix = 'sign:';

  static String cardIdForSign(String signId) => '$cardIdPrefix$signId';

  static String? signIdFromCardId(String cardId) {
    if (!cardId.startsWith(cardIdPrefix)) return null;
    final id = cardId.substring(cardIdPrefix.length);
    return id.isEmpty ? null : id;
  }

  final Map<String, RoadSign> _signsById;
  final Map<String, List<RoadSign>> _signsByKind;
  final Map<int, RoadSign> _signByQuizId;

  List<RoadSign> get signs => List.unmodifiable(_signsById.values);
  bool get isEmpty => _signsById.isEmpty;

  RoadSign? getSign(String id) => _signsById[id];

  /// Returns the first bundled road sign linked to official question [quizId].
  RoadSign? signForQuizId(int quizId) => _signByQuizId[quizId];

  List<RoadSign> signsForKind(String kind) =>
      _signsByKind[kind] ?? const <RoadSign>[];

  /// Returns non-empty sign groups ordered by [signKindCatalog].
  List<(SignKindMeta, List<RoadSign>)> groupedSigns({String? filterKind}) {
    final result = <(SignKindMeta, List<RoadSign>)>[];
    for (final meta in signKindCatalog) {
      if (filterKind != null && meta.kind != filterKind) continue;
      final list = _signsByKind[meta.kind];
      if (list != null && list.isNotEmpty) {
        result.add((meta, list));
      }
    }
    return result;
  }

  static Future<SignsRepository> load({AssetBundle? bundle}) async {
    final source = await (bundle ?? rootBundle).loadString(assetKey);
    return fromJsonString(source);
  }

  static SignsRepository fromJsonString(String source) {
    final doc = jsonDecode(source) as Map<String, Object?>;
    final rawSigns = (doc['signs'] as List?) ?? const [];
    final byId = <String, RoadSign>{};
    final byKind = <String, List<RoadSign>>{};
    final byQuizId = <int, RoadSign>{};

    for (final entry in rawSigns.whereType<Map<String, Object?>>()) {
      final id = entry['id'] as String;
      final kind = entry['kind'] as String;
      final license = entry['license'] as String;
      final sign = RoadSign(
        id: id,
        file: entry['file'] as String,
        kind: kind,
        nameIt: entry['name_it'] as String,
        meaningEn: (entry['meaning_en'] as String?) ?? '',
        meaningNe: (entry['meaning_ne'] as String?) ?? '',
        review: (entry['review'] as String?) ?? 'draft',
        license: license,
        licenseUrl:
            (entry['license_url'] as String?) ?? _defaultLicenseUrl(license),
        author: entry['author'] as String,
        source: entry['source'] as String,
        quizIds: List.unmodifiable(
          ((entry['quiz_ids'] as List?) ?? const []).cast<int>(),
        ),
        officialRef: (entry['official_ref'] as String?)?.trim(),
        assetPathOverride: entry['asset_path_override'] as String?,
      );
      byId[id] = sign;
      (byKind[kind] ??= []).add(sign);
      for (final qid in sign.quizIds) {
        byQuizId.putIfAbsent(qid, () => sign);
      }
    }

    return SignsRepository._(
      Map.unmodifiable(byId),
      Map.unmodifiable(
        byKind.map((k, v) => MapEntry(k, List<RoadSign>.unmodifiable(v))),
      ),
      Map.unmodifiable(byQuizId),
    );
  }

  static String _defaultLicenseUrl(String license) {
    final lower = license.toLowerCase();
    if (lower.contains('by-sa 4.0')) {
      return 'https://creativecommons.org/licenses/by-sa/4.0/';
    }
    if (lower.contains('by-sa 3.0')) {
      return 'https://creativecommons.org/licenses/by-sa/3.0/';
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
    return 'https://creativecommons.org/publicdomain/mark/1.0/';
  }
}
