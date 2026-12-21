import 'package:fsrs/fsrs.dart' as fsrs;

import 'rating.dart';

/// The only conversion from a domain [Rating] to the pinned `fsrs` package
/// (ADR 0002 rule 7). UI confidence never reaches the scheduler directly.
fsrs.Rating toFsrsRating(Rating rating) => switch (rating) {
      Rating.again => fsrs.Rating.again,
      Rating.hard => fsrs.Rating.hard,
      Rating.good => fsrs.Rating.good,
      Rating.easy => fsrs.Rating.easy,
    };
