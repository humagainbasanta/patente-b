// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import '../widgets/draft_badge.dart';
import 'app_destination.dart';

/// Responsive application shell supporting compact phone bottom navigation
/// (`< 600dp`), medium `NavigationRail` (`600–839dp`), and expanded tablet
/// `NavigationRail` (`≥ 840dp`), while remaining overflow-free at 200% text
/// scale (`docs/ui/DESIGN.md` §2.3, §3.1).
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.selectedDestination,
    required this.onDestinationSelected,
    required this.onOpenSettings,
    required this.body,
    this.title,
    this.dueCount = 0,
    this.showDraftBadge = false,
    this.extraAppBarActions = const [],
  });

  final AppDestination selectedDestination;
  final ValueChanged<AppDestination> onDestinationSelected;
  final VoidCallback onOpenSettings;
  final Widget body;
  final String? title;
  final int dueCount;
  final bool showDraftBadge;
  final List<Widget> extraAppBarActions;

  Widget _iconWithOptionalBadge(
    BuildContext context,
    AppDestination destination, {
    required bool selected,
  }) {
    final iconWidget = Icon(
      selected ? destination.selectedIcon : destination.icon,
    );
    if (destination != AppDestination.review || dueCount <= 0) {
      return iconWidget;
    }
    final l10n = AppLocalizations.of(context);
    final labelText = dueCount > 99 ? '99+' : '$dueCount';
    return Semantics(
      label: l10n.navDueBadgeSemantics(dueCount),
      child: Badge(
        label: Text(
          labelText,
          style: AppTypography.tabular(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
        child: iconWidget,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effectiveTitle = title ?? selectedDestination.label(l10n);

    return AppBar(
      title: Text(
        effectiveTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.forText(
          context.appTypography.title,
          effectiveTitle,
        ),
        textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
      ),
      actions: [
        ...extraAppBarActions,
        IconButton(
          key: const Key('app_shell_settings_button'),
          tooltip: l10n.navSettingsTooltip,
          onPressed: onOpenSettings,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    );
  }

  Widget _buildBodyWithOptionalDraftStrip(BuildContext context) {
    if (!showDraftBadge) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space4,
            vertical: AppSpacing.space1,
          ),
          child: const Align(
            alignment: Alignment.centerLeft,
            child: DraftBadge(),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);
    final l10n = AppLocalizations.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    if (windowClass == WindowClass.compact) {
      return Scaffold(
        appBar: _buildAppBar(context),
        body: SafeArea(
          top: false,
          child: _buildBodyWithOptionalDraftStrip(context),
        ),
        bottomNavigationBar: textScale > 1.35
            ? _AccessibleScrollableBottomNav(
                selectedDestination: selectedDestination,
                onDestinationSelected: onDestinationSelected,
                dueCount: dueCount,
              )
            : NavigationBar(
                selectedIndex: selectedDestination.index,
                onDestinationSelected: (i) =>
                    onDestinationSelected(AppDestination.values[i]),
                destinations: [
                  for (final dest in AppDestination.values)
                    NavigationDestination(
                      icon: _iconWithOptionalBadge(
                        context,
                        dest,
                        selected: false,
                      ),
                      selectedIcon: _iconWithOptionalBadge(
                        context,
                        dest,
                        selected: true,
                      ),
                      label: dest.label(l10n),
                    ),
                ],
              ),
      );
    }

    final extended = windowClass == WindowClass.expanded && textScale < 1.6;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: NavigationRail(
                      extended: extended,
                      labelType: extended
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      selectedIndex: selectedDestination.index,
                      onDestinationSelected: (i) =>
                          onDestinationSelected(AppDestination.values[i]),
                      trailing: Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.space4,
                            ),
                            child: IconButton(
                              key: const Key('app_shell_rail_settings_button'),
                              tooltip: l10n.navSettingsTooltip,
                              onPressed: onOpenSettings,
                              icon: const Icon(Icons.settings_outlined),
                            ),
                          ),
                        ),
                      ),
                      destinations: [
                        for (final dest in AppDestination.values)
                          NavigationRailDestination(
                            icon: _iconWithOptionalBadge(
                              context,
                              dest,
                              selected: false,
                            ),
                            selectedIcon: _iconWithOptionalBadge(
                              context,
                              dest,
                              selected: true,
                            ),
                            label: Text(
                              dest.label(l10n),
                              textHeightBehavior:
                                  AppTypography.devanagariTextHeightBehavior,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAppBar(context),
                  Expanded(child: _buildBodyWithOptionalDraftStrip(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Accessible horizontally scrollable bottom navigation bar used on compact
/// screens when system text scaling exceeds `1.35x` (such as 200% font scale),
/// preventing label truncation and `RenderFlex` overflow while preserving
/// `≥ 48dp` targets and full screen-reader semantics.
class _AccessibleScrollableBottomNav extends StatelessWidget {
  const _AccessibleScrollableBottomNav({
    required this.selectedDestination,
    required this.onDestinationSelected,
    required this.dueCount,
  });

  final AppDestination selectedDestination;
  final ValueChanged<AppDestination> onDestinationSelected;
  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space2,
            ),
            child: Row(
              children: [
                for (final dest in AppDestination.values) ...[
                  _ScrollableNavItem(
                    destination: dest,
                    label: dest.label(l10n),
                    selected: dest == selectedDestination,
                    dueCount: dest == AppDestination.review ? dueCount : 0,
                    onTap: () => onDestinationSelected(dest),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollableNavItem extends StatelessWidget {
  const _ScrollableNavItem({
    required this.destination,
    required this.label,
    required this.selected,
    required this.dueCount,
    required this.onTap,
  });

  final AppDestination destination;
  final String label;
  final bool selected;
  final int dueCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final bg = selected ? colors.primaryContainer : Colors.transparent;
    final fg = selected ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    final semanticLabel = dueCount > 0
        ? '$label, ${l10n.navDueBadgeSemantics(dueCount)}'
        : label;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadii.buttonBorder,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppTouchTargets.minSize,
            minHeight: AppTouchTargets.minSize,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space3,
              vertical: AppSpacing.space2,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadii.buttonBorder,
              border: selected ? Border.all(color: colors.primary) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  color: fg,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.space2),
                Text(
                  dueCount > 0 ? '$label ($dueCount)' : label,
                  style: AppTypography.forText(
                    context.appTypography.labelLarge.copyWith(color: fg),
                    label,
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
