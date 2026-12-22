import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../ui/ui.dart';

/// Settings › About › Road sign images attribution screen (`SIG-001`): lists
/// every bundled Wikimedia Commons road sign with name, author, licence name
/// and URL (including CC BY-SA links), and Commons source URL.
class SignsAttributionScreen extends ConsumerWidget {
  const SignsAttributionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final signsAsync = ref.watch(signsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signsAttributionHeading)),
      body: signsAsync.when(
        loading: () => Center(child: Text(l10n.signsAttributionHeading)),
        error: (err, _) => Center(child: Text('$err')),
        data: (repo) {
          if (repo.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Text(
                  l10n.signsAttributionEmpty,
                  textAlign: TextAlign.center,
                  style: context.appTypography.bodyMedium,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxExamContentWidth,
              ),
              child: ListView.separated(
                key: const Key('signs_attribution_list'),
                padding: const EdgeInsets.all(AppSpacing.space4),
                itemCount: repo.signs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.space2),
                itemBuilder: (context, index) {
                  final sign = repo.signs[index];
                  return Card(
                    key: Key('signs_attribution_${sign.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sign.nameIt,
                            style: context.appTypography.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            '${l10n.signsAuthorLabel}: ${sign.author}',
                            style: context.appTypography.bodyMedium,
                          ),
                          Text(
                            '${l10n.signsLicenseLabel}: ${sign.license} — ${sign.licenseUrl}',
                            style: context.appTypography.caption,
                          ),
                          Text(
                            '${l10n.signsSourceLabel}: ${sign.source}',
                            style: context.appTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
