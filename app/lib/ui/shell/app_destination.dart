// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Top-level navigation destinations (`docs/PRODUCT.md`, `docs/ui/DESIGN.md` §3.1).
enum AppDestination {
  learn,
  review,
  dictionary,
  exam,
  progress;

  String label(AppLocalizations l10n) => switch (this) {
    AppDestination.learn => l10n.navLearn,
    AppDestination.review => l10n.navReview,
    AppDestination.dictionary => l10n.navDictionary,
    AppDestination.exam => l10n.navExam,
    AppDestination.progress => l10n.navProgress,
  };

  IconData get icon => switch (this) {
    AppDestination.learn => Icons.menu_book_outlined,
    AppDestination.review => Icons.style_outlined,
    AppDestination.dictionary => Icons.search_rounded,
    AppDestination.exam => Icons.assignment_outlined,
    AppDestination.progress => Icons.insights_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppDestination.learn => Icons.menu_book_rounded,
    AppDestination.review => Icons.style_rounded,
    AppDestination.dictionary => Icons.search_rounded,
    AppDestination.exam => Icons.assignment_turned_in_rounded,
    AppDestination.progress => Icons.insights_rounded,
  };
}
