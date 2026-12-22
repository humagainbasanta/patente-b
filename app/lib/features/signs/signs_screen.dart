import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/signs_repository.dart';
import '../../ui/ui.dart';

/// Real Italian road signs browser (`SIG-001`), grouped by Ministry sign kind
/// (Pericolo, Precedenza, Divieto, Obbligo, Indicazione, Pannelli integrativi,
/// Lavori, Segnaletica orizzontale, Semafori, Agenti, ...).
class SignsScreen extends ConsumerStatefulWidget {
  const SignsScreen({super.key, this.initialKind});

  final String? initialKind;

  @override
  ConsumerState<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends ConsumerState<SignsScreen> {
  String? _selectedKind;

  @override
  void initState() {
    super.initState();
    _selectedKind = widget.initialKind;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signsAsync = ref.watch(signsRepositoryProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final supportCode = settings.supportLocaleCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signsScreenTitle)),
      body: signsAsync.when(
        loading: () => Center(child: Text(l10n.signsScreenTitle)),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Text('$err'),
          ),
        ),
        data: (repo) {
          if (repo.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxFocusedContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Card(
                    key: const Key('signs_empty_state'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.signpost_outlined,
                            size: 48,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: AppSpacing.space3),
                          Text(
                            l10n.signsEmptyTitle,
                            textAlign: TextAlign.center,
                            style: context.appTypography.title,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            l10n.signsEmptyBody,
                            textAlign: TextAlign.center,
                            style: context.appTypography.bodyMedium,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final allGroups = repo.groupedSigns();
          final activeFilter =
              _selectedKind != null &&
                  allGroups.any((g) => g.$1.kind == _selectedKind)
              ? _selectedKind
              : null;
          final visibleGroups = repo.groupedSigns(filterKind: activeFilter);
          final width = MediaQuery.sizeOf(context).width;
          final scale = MediaQuery.textScalerOf(context).scale(1.0);
          final crossAxisCount = width >= AppBreakpoints.expandedMin
              ? (scale >= 1.6 ? 2 : 4)
              : width >= AppBreakpoints.mediumMin
              ? (scale >= 1.6 ? 2 : 3)
              : (scale >= 1.6 ? 1 : 2);

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxExamContentWidth,
              ),
              child: ListView(
                key: const Key('signs_grid_list'),
                padding: const EdgeInsets.all(AppSpacing.space4),
                children: [
                  if (allGroups.length > 1) ...[
                    Wrap(
                      spacing: AppSpacing.space2,
                      runSpacing: AppSpacing.space1,
                      children: [
                        ChoiceChip(
                          key: const Key('signs_filter_all'),
                          label: Text(l10n.dictFilterAll),
                          selected: activeFilter == null,
                          onSelected: (_) =>
                              setState(() => _selectedKind = null),
                        ),
                        for (final (meta, items) in allGroups)
                          ChoiceChip(
                            key: Key('signs_filter_${meta.kind}'),
                            label: Text('${meta.titleIt} (${items.length})'),
                            selected: activeFilter == meta.kind,
                            onSelected: (_) =>
                                setState(() => _selectedKind = meta.kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space4),
                  ],
                  for (var g = 0; g < visibleGroups.length; g++) ...[
                    Builder(
                      builder: (context) {
                        final (meta, items) = visibleGroups[g];
                        final subtitle = meta.subtitle(supportCode);
                        return Column(
                          key: Key('signs_group_${meta.kind}'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${meta.titleIt} · ${items.length}',
                              style: context.appTypography.title,
                            ),
                            if (subtitle != meta.titleIt) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: AppTypography.forText(
                                  context.appTypography.caption.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  subtitle,
                                ),
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.space2),
                            _SignsGridSection(
                              signs: items,
                              crossAxisCount: crossAxisCount,
                              supportLocaleCode: supportCode,
                              onTapSign: (sign) =>
                                  context.push(AppRoutes.signDetail(sign.id)),
                            ),
                          ],
                        );
                      },
                    ),
                    if (g + 1 < visibleGroups.length)
                      const SizedBox(height: AppSpacing.space5),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SignsGridSection extends StatelessWidget {
  const _SignsGridSection({
    required this.signs,
    required this.crossAxisCount,
    required this.supportLocaleCode,
    required this.onTapSign,
  });

  final List<RoadSign> signs;
  final int crossAxisCount;
  final String supportLocaleCode;
  final ValueChanged<RoadSign> onTapSign;

  @override
  Widget build(BuildContext context) {
    final rows = <List<RoadSign>>[];
    for (var i = 0; i < signs.length; i += crossAxisCount) {
      rows.add(
        signs.sublist(
          i,
          i + crossAxisCount > signs.length ? signs.length : i + crossAxisCount,
        ),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var c = 0; c < crossAxisCount; c++) ...[
                  if (c > 0) const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: c < rows[r].length
                        ? _SignGridTile(
                            sign: rows[r][c],
                            supportLocaleCode: supportLocaleCode,
                            onTap: () => onTapSign(rows[r][c]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
          if (r + 1 < rows.length) const SizedBox(height: AppSpacing.space3),
        ],
      ],
    );
  }
}

class _SignGridTile extends StatelessWidget {
  const _SignGridTile({
    required this.sign,
    required this.supportLocaleCode,
    required this.onTap,
  });

  final RoadSign sign;
  final String supportLocaleCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final meaning = sign.meaning(supportLocaleCode);

    return Card(
      key: Key('sign_card_${sign.id}'),
      child: InkWell(
        borderRadius: AppRadii.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 88,
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.space2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadii.chipBorder,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Image.asset(
                  sign.assetPath,
                  fit: BoxFit.contain,
                  semanticLabel: sign.nameIt,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(Icons.signpost_outlined, size: 32),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                sign.nameIt,
                textAlign: TextAlign.center,
                style: context.appTypography.labelLarge,
              ),
              if (meaning.isNotEmpty && meaning != sign.nameIt) ...[
                const SizedBox(height: 2),
                Text(
                  meaning,
                  textAlign: TextAlign.center,
                  style: AppTypography.forText(
                    context.appTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    meaning,
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ],
              if (sign.quizIds.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  l10n.signsQuizCount(sign.quizIds.length),
                  textAlign: TextAlign.center,
                  style: AppTypography.tabular(
                    context.appTypography.caption.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
