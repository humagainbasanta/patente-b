# packages/learning

Pure Dart domain package owned by Claude (see `agents/CLAUDE.md`). No Flutter, persistence or UI code.

- `Rating`, `Confidence`, `RetrievalAttempt`, `mapRating`: the rating table in `docs/LEARNING_ENGINE.md`.
- `toFsrsRating`: the only place a domain rating becomes an `fsrs` rating (ADR 0002 rule 7).
- `test/fsrs_reference_test.dart`: reference-parity checks against the pinned `fsrs 2.0.1`.

```
dart pub get
dart format --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```
