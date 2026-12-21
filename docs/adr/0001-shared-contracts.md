# ADR 0001 — Shared contracts, ownership and the M1 vertical slice

**Status:** Accepted by owner-appointed integrator (Claude), 2026-12-21. Owner may amend.
**Supersedes:** ownership lines in AGENTS.md where they conflict (see "Roles").

## Roles (owner decision, 2026-12-21)
| Agent | Owns | Branch prefix |
|---|---|---|
| **Claude** | Integrator: issue board, reviews, merges, release gate, CI review. Also `packages/learning`, `content/`, `schemas/`, `tools/content/`, media/audio assets (Muse role absorbed until a fourth agent exists). | `agent/claude-*`, `integrator/*` |
| **Codex** | App platform: Dart workspace, `app/` scaffold, `app/lib/core/` (DI, routing, persistence, services), Drift database and repository implementations, content-pack loader, TTS service, Android config, `.github/workflows/`. | `agent/codex-*` |
| **Antigravity** | UI: `app/lib/features/**`, `app/lib/ui/**` (design system, theme, widgets), localisation strings, accessibility, widget and golden tests. | `agent/antigravity-*` |

Every change reaches `main` by pull request (branch protection is on). Claude merges after CI is green and the diff is reviewed. Agents never push to `main`, never edit another owner's paths without an issue, and keep a handoff file per issue in `docs/handoffs/`.

## Toolchain (pinned)
- Flutter **3.50.3** stable, Dart **3.14.3** (bundled). CI uses the same version.
- Android: compileSdk/targetSdk = latest installed stable platform; **minSdk 26**; Java 17 for Gradle.
- Application ID: `com.patenteitaliano.app` (placeholder until the product name is cleared; rename before any store release).

## Repository layout
```
pubspec.yaml              Dart pub workspace root (Codex): workspace: [app, packages/learning]
app/                      Flutter Android app (package: patente_italiano)
  lib/main.dart           Codex
  lib/core/               Codex: di/, router/, db/ (Drift), content/, speech/
  lib/ui/                 Antigravity: theme, tokens, shared widgets
  lib/features/           Antigravity: onboarding, home, lesson, review, dictionary, exam, progress, settings
  assets/content/         built content pack (Claude) — generated from content/, do not hand-edit
  assets/media/           images (Claude), referenced by the pack manifest
  assets/audio/           optional bundled audio (Claude)
  test/, integration_test/
packages/learning/        pure Dart domain (Claude) — no Flutter imports
content/                  source content JSON (Claude)
schemas/                  JSON schemas (Claude, integrator approval)
tools/content/            pack builder + validator (Claude)
```

## Approved dependencies (app)
`flutter_riverpod` (state), `go_router` (navigation), `drift` + `drift_flutter` + `sqlite3_flutter_libs` (persistence), `path_provider`, `flutter_tts` (offline Android TextToSpeech), `uuid`, `flutter_localizations`/`intl`, `material_ui` (Material widgets; replaces the deprecated `package:flutter/material.dart` in Flutter ≥3.47 — owner-approved 2026-12-21, publisher flutter.dev). Dev: `drift_dev`, `build_runner`, `flutter_lints`. Anything else needs an issue and integrator approval. No network, analytics, ads, accounts or LLM packages in M1. No INTERNET permission in the release manifest for M1.

## Domain contract (`packages/learning`, Claude implements in LRN-004; others code against it)
All times are UTC `DateTime`. IDs are strings.

```dart
enum Skill { imageRecognition, meaningRecall, production, listening, contextUsage, ruleUnderstanding }
enum Direction { itToSupport, supportToIt, audioToIt, imageToIt, none }
enum CardStatus { newCard, learning, review, relearning, suspended }
enum MasteryLabel { newItem, learning, practising, strong, needsReview }

class CardKey { String conceptId; Skill skill; Direction direction; String variantGroup; String get id; } // id = "$conceptId|${skill.name}|${direction.name}|$variantGroup"

class CardState {
  String cardId; CardStatus status;
  double? stability; double? difficulty; int? step;
  DateTime? due; DateTime? lastReview;
  int reps; int lapses; String schedulerConfig; // e.g. "fsrs-2.0.1/fsrs6-default-v1/r0.90"
}

enum EventKind { exposure, scored, extraPractice, undo }
class ReviewEvent {
  String eventId;          // = attemptId (idempotency key)
  String sessionId; String cardId; EventKind kind; DateTime at;
  Rating? rating; Grade grade; Set<ErrorCategory> errors;
  Confidence? confidence; bool hintUsed; bool revealedBeforeRecall; int? latencyMs;
  CardState before; CardState after;
  String contentVersion; String? compensatesEventId; // for undo
}

abstract interface class LearnerStore {           // Codex implements with Drift; Claude ships InMemoryLearnerStore
  Future<T> transaction<T>(Future<T> Function() body);
  Future<CardState?> card(String cardId);
  Future<void> putCard(CardState s);
  Future<ReviewEvent?> event(String eventId);
  Future<void> appendEvent(ReviewEvent e);
  Future<ReviewEvent?> lastEventInSession(String sessionId);
  Future<List<CardState>> dueCards(DateTime nowUtc, {int limit});
  Future<List<ReviewEvent>> eventsForCard(String cardId);
  Future<SessionState?> session(String sessionId);
  Future<void> putSession(SessionState s);
}

class LearningService {                             // Claude
  LearningService(LearnerStore store, Clock clock, {SchedulerConfig config});
  Future<AttemptResult> recordAttempt(AttemptCommand c); // atomic, idempotent on attemptId
  Future<UndoResult> undoLast(String sessionId);
  Future<List<QueueItem>> buildQueue(QueueRequest r);   // LRN-005
  Future<MasteryLabel> mastery(String cardId);           // LRN-006
}
```
`AttemptCommand`, `AttemptResult`, `SessionState`, `QueueItem`, `Clock` are defined in LRN-004; until merged, UI uses the fake in `packages/learning/lib/testing.dart`.

## Content contract (`schemas/content-pack.schema.json`, Claude, CNT-001)
A pack is `app/assets/content/pack.json`:
```
{ "pack_id": "core", "version": "1.0.0-draft", "content_status": "draft",
  "locales": ["it","en","ne"],
  "concepts": [ {vocabulary record per schemas/vocabulary.schema.json + "image": "media/<file>.webp"|null, "image_alt": {"en":..,"ne":..}} ],
  "lessons": [ { "id": "les_strada_01", "title": {"it":..,"en":..,"ne":..}, "concept_ids": [...],
                 "steps": [ Exercise, ... ] } ] }
Exercise = { "id", "type": "discover"|"choice"|"image_choice"|"typed"|"listen_choice"|"true_false"|"order",
             "concept_id", "skill", "direction", "prompt": {...}, "options": [{"id","text"|"image"}],
             "answer": {...per type, matches packages/learning grader keys}, "policy": {"forgive_accents","forgive_articles"},
             "feedback": {"en":..,"ne":..} }
```
Draft content is visibly labelled "Draft – not reviewed" in the app until human review.

## Speech
`SpeechService { Future<List<Voice>> italianVoices(); Future<void> speak(String text, {double rate}); Future<void> stop(); SpeechStatus status(); }` — Codex, on `flutter_tts`. If no offline Italian voice exists, the UI shows a text fallback and a "how to install an Italian voice" hint; never a silent failure.

## M1 exit (the "first complete lesson")
Fresh install on emulator in airplane mode → onboarding (support language EN/NE) → Lesson 1 (8 road terms: discover, choice, image choice, listening, typed) → feedback with correct answer and reason → 3 confidence buttons → review queue shows due items → kill app, reopen, progress intact → Dictionary lists the 8 terms with audio. All CI checks green; APK debug build attached to the PR.
