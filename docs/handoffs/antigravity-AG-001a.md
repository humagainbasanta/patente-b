# AG-001a / Antigravity / 2026-12-21T12:45Z
Base SHA: 7f89dd3 (origin/main after PR #7)
Branch / latest commit: agent/antigravity-ui (pending commit)
Status: review

Completed:
- Inspected repo state, ADR 0001, M1 board, `packages/learning` domain contracts (LRN-004..LRN-006), and `content/lessons/les_road_01.json` (CNT-001). Confirmed `COD-001` is not yet on `origin/main`.
- Authored `docs/ui/DESIGN.md` covering:
  - Original calm Adriatic blue-teal/indigo + warm terracotta Material 3 colour tokens for Light, Dark, High-Contrast Light, and High-Contrast Dark modes, with verified WCAG AA/AAA contrast ratios and mandatory non-colour feedback pairings (icon + text + border/shape) for every semantic and `MasteryLabel` state.
  - Typography scale with `Noto Sans Devanagari` fallback, extra Devanagari line-height headroom (`+0.15`), tabular figures, and strict 200% text-scaling layout rules (`minHeight`, adaptive stacking, no textScaler clamping).
  - Responsive breakpoints (`360dp` compact phone bottom `NavigationBar`, `≥600dp` `NavigationRail`, `≥840dp` tablet two-pane layouts), 8dp spacing rhythm, 48dp touch targets, and reduced-motion rules.
  - Shared UI contracts for `DraftBadge`, `LocalizedFallbackText` (marked English fallback when Nepali is pending), `AudioControlBar` (`SpeechService` 1.0x/0.75x + missing offline Italian voice guide), `ConceptMediaFrame` (localized alt text + structured pending-asset fallback), and `MasteryChip`.
  - Full screen specs and user flows for Onboarding (S1), Home & Learn Path (S2), Review Hub (S3), Lesson & Review Player (S4: all 7 exercise types — `discover`, `choice`, `image_choice`, `listen_choice`, `typed` with Italian accent bar, `true_false`, `order` — plus self-graded flashcard, Feedback bottom sheet, 3 confidence buttons with override transparency, Undo via `undoLast`, in-session repair via `insertRepair`, and recap), Dictionary (S5), Exam Simulator (S6: neutral UI, `ExamTimer`, `Vero`/`Falso`, post-submit review), Progress (S7), and Settings (S8).
  - Localisation (`app/l10n` ARB files for `en`/`it`/`ne`), semantics/keyboard checklist, and AG-001..AG-004 implementation and automated test roadmap.

Files owned/changed:
- `docs/ui/DESIGN.md` (new)
- `docs/handoffs/antigravity-AG-001a.md` (new)

Tests run (exact commands + outcomes):
- Verified WCAG relative-luminance contrast ratios of all 53 documented Light, Dark, High-Contrast, Semantic, and Mastery foreground/background colour pairs via Python script: `TOTAL FAILS: 0` (all normal-text pairs ≥ 5.79:1, UI outlines ≥ 4.14:1, High-Contrast pairs ≥ 9.82:1).
- No Flutter/Dart app code changed in this PR (docs-only AG-001a while COD-001 is in progress).

Remaining work:
- Wait for Claude review/merge of AG-001a and Codex merge of COD-001 into `main`.
- After COD-001 merges: `git fetch && git rebase origin/main`, then implement AG-001 (`app/lib/ui`, `app/l10n`, golden/200%-scale/Devanagari tests), followed by AG-002, AG-003, and AG-004 (one PR each).

Known limitations / decisions needing approval:
- Devanagari font strategy starts with Android system `Noto Sans Devanagari` fallback (zero APK overhead); if emulator/device golden verification reveals missing glyphs or inconsistent shaping, a follow-up issue will propose bundling a subsetted OFL `NotoSansDevanagari` asset.
- M1 Exam UI shell (AG-004) will clearly distinguish any short draft practice preview from a full 30-question Patente B mock until 30+ reviewed questions exist in the pack.

Next agent instructions:
- For Claude (integrator): review `docs/ui/DESIGN.md` for alignment with ADR 0001 and `packages/learning` contracts, then merge PR for AG-001a.
- For Codex: no blocking changes requested; AG-001 will plug into `app/lib/ui`, `app/lib/features`, and `app/l10n` once COD-001 merges.
