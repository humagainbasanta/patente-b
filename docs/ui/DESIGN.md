# Patente Italiano — UI Design System & Screen Specifications (AG-001a)

**Status:** Draft for integrator review (AG-001a)  
**Owner:** Antigravity (UI & Accessibility)  
**Binding references:** `docs/adr/0001-shared-contracts.md`, `docs/PRODUCT.md`, `docs/LEARNING_ENGINE.md`, `docs/CONTENT.md`, `docs/DELIVERY.md`, `packages/learning`, `content/lessons/les_road_01.json`  
**Target platform:** Android-first Flutter (Material 3, Flutter 3.50.3 / Dart 3.14.3, `minSdk 26`), 100% offline core.

---

## 1. Visual Identity & Design Principles

Patente Italiano is an independent, calm study companion for adult learners preparing for Italy's Patente B driving-theory exam in Italian, with English (`en`) and Nepali (`ne`) explanatory support.

1. **Original, calm visual identity**: Deep Adriatic blue-teal primary paired with warm road-sign terracotta/amber accents on warm paper-neutral surfaces. No mascots, cartoon owls, neon gamification, hearts/lives, or imitation of Duolingo or other learning brands.
2. **Evidence over gimmicks**: Progress reflects independent retrieval and mock accuracy (`MasteryLabel`, `examReadiness`), never XP farming or punitive streak locks.
3. **Italian is canonical; support languages explain**: Italian target terms and exam statements always have clear visual primacy; English and Nepali support text is clearly differentiated and never substitutes for Italian exam text.
4. **Accessibility by construction**: Every screen works at **200% text scaling**, supports **Devanagari** (`ne`) without glyph/matra clipping, provides **non-colour feedback** for every semantic state, meets **48dp minimum touch targets**, supports **keyboard & TalkBack screen readers**, and honours **reduced motion** and **high contrast**.
5. **Honest offline states**: Draft content (`content_status == "draft"`), missing Nepali translations, missing images, and missing offline Italian TTS voices are surfaced clearly and constructively — never silently hidden or faked.

---

## 2. Design Tokens

All tokens will live in `app/lib/ui/tokens/` (`colors.dart`, `typography.dart`, `spacing.dart`, `motion.dart`, `radii.dart`) and expose a Material 3 `ThemeData` plus typed `ThemeExtension`s (`AppSemanticColors`, `AppSpacing`, `AppTypography`).

### 2.1 Colour System (Material 3 + Semantic Extensions)

Calm Adriatic teal-blue + indigo-slate palette with warm ochre/terracotta accents. All text/background pairs are specified to meet **WCAG AA** (`≥ 4.5:1` normal text, `≥ 3.0:1` large text & non-text UI) in standard themes and **WCAG AAA** (`≥ 7.0:1` text) in High Contrast mode.

#### Core Surface & Brand Tokens

| Token | Light | Dark | High-Contrast Light | High-Contrast Dark | Usage & Min Contrast |
|---|---|---|---|---|---|
| `primary` | `#0F5C6E` | `#74C7D8` | `#083C49` | `#9CE5F4` | Primary CTAs, active nav indicator, Italian focus highlights (`7.18:1` on light `surface`, `9.44:1` dark) |
| `onPrimary` | `#FFFFFF` | `#003540` | `#FFFFFF` | `#001F26` | Text/icons on `primary` (`7.56:1` light, `6.89:1` dark) |
| `primaryContainer` | `#D4EEF4` | `#164B58` | `#BCE6F0` | `#0E3B46` | Selected chips, audio card tint, active step fill |
| `onPrimaryContainer` | `#06323D` | `#D4EEF4` | `#001D24` | `#FFFFFF` | Text/icons inside `primaryContainer` (`11.32:1` light, `7.95:1` dark) |
| `secondary` | `#394B72` | `#B2C5F0` | `#1F2E4F` | `#D2E0FF` | Secondary actions, grammar/rule tags, dictionary metadata (`8.23:1` light, `10.51:1` dark) |
| `onSecondary` | `#FFFFFF` | `#162749` | `#FFFFFF` | `#081630` | Text/icons on `secondary` |
| `secondaryContainer` | `#DFE7F8` | `#27385C` | `#CEDBF5` | `#1C2A47` | Exam neutral badges, info panels |
| `onSecondaryContainer` | `#162442` | `#DFE7F8` | `#0B152B` | `#FFFFFF` | Text inside `secondaryContainer` (`12.40:1` light, `9.37:1` dark) |
| `tertiary` (Warm Accent) | `#9A4D12` | `#F5B17A` | `#6E3304` | `#FFD0A8` | Warm highlight for "Need practice", focus callouts (`5.79:1` light, `9.92:1` dark) |
| `onTertiary` | `#FFFFFF` | `#4A2000` | `#FFFFFF` | `#2B1100` | Text/icons on `tertiary` |
| `tertiaryContainer` | `#FCE7D6` | `#69340B` | `#F7D7BC` | `#4F2506` | Caution / draft / warm tip backgrounds |
| `onTertiaryContainer` | `#401C02` | `#FCE7D6` | `#291000` | `#FFFFFF` | Text inside `tertiaryContainer` (`12.66:1` light, `8.37:1` dark) |
| `surface` | `#FAF9F6` | `#121619` | `#FFFFFF` | `#0B0E10` | Main page background (warm off-white paper reduces glare) |
| `surfaceContainerLow` | `#F3F2EE` | `#1A2024` | `#F4F5F7` | `#14191D` | Cards, option tiles, dictionary list rows |
| `surfaceContainerHigh` | `#E8E7E1` | `#252C32` | `#E3E6EA` | `#1E252B` | Progress tracks, secondary sheets, input fills |
| `onSurface` | `#171D20` | `#EAEFF2` | `#000000` | `#FFFFFF` | Primary body & Italian prompt text (`16.18:1` light, `15.70:1` dark) |
| `onSurfaceVariant` | `#48545B` | `#B4C0C7` | `#263036` | `#DCE4E8` | Captions, metadata, helper labels (`7.40:1` light, `9.79:1` dark) |
| `outline` | `#6E7B82` | `#89969E` | `#3B464D` | `#B5C2CA` | Input borders, unselected cards (`4.14:1` light, `5.99:1` dark UI contrast) |
| `outlineVariant` | `#CFD6DA` | `#394349` | `#6E7B82` | `#89969E` | Subtle dividers (never sole boundary for interactive controls) |

#### Semantic Feedback & Mastery Tokens (Mandatory Non-Colour Pairing)

Colour is **never** the sole carrier of meaning. Every semantic token below is bound to a mandatory icon, text label, and border style:

| Semantic State | Light Fill / Ink / Border | Dark Fill / Ink / Border | Required Icon | Required Text Pattern | Border / Shape Cue |
|---|---|---|---|---|---|
| **Correct / Passed** | `#E2F4EA` / `#135D38` / `#1E7E4E` | `#143625` / `#8CE0B2` / `#4BC486` | `Icons.check_circle_rounded` | "Correct" / "Passed" | `2dp` solid border |
| **Correct with Warning** *(forgiven article/accent)* | `#FEF3DC` / `#704700` / `#A86D00` | `#3B2A0C` / `#F7CE7E` / `#DDA53E` | `Icons.info_rounded` | "Correct — check article/accent" | `2dp` solid border + warning chip |
| **Incorrect / Failed** | `#FDE8E8` / `#8F1D24` / `#C42B33` | `#3E171A` / `#F7A1A6` / `#E56A72` | `Icons.cancel_rounded` | "Not quite" / "Not passed" | `2dp` solid border + strikethrough on wrong input |
| **Skipped / Assisted** | `#E8EDF2` / `#374752` / `#5A6E7C` | `#232D35` / `#C2D0DA` / `#8CA0AE` | `Icons.visibility_rounded` / `Icons.skip_next_rounded` | "Revealed" / "Hint used" / "Skipped" | `1.5dp` dashed border |
| **Draft / Unreviewed** | `#FCE7D6` / `#5C2B04` / `#9A4D12` | `#442309` / `#F7C397` / `#D98B4C` | `Icons.edit_note_rounded` | "Draft – not reviewed" | Pill badge with border |
| **Fallback Language** *(missing `ne`)* | `#DFE7F8` / `#162442` / `#394B72` | `#22304D` / `#C7D6F5` / `#7C97D4` | `Icons.translate_rounded` | "English (Nepali pending)" | Small bordered chip |
| **Mastery: `newItem`** | `#ECEFF1` / `#45525A` | `#242B30` / `#C5D0D6` | `Icons.fiber_new_rounded` | "New" | Outlined pill |
| **Mastery: `learning`** | `#DFE7F8` / `#1D3563` | `#202F4D` / `#B8CCF5` | `Icons.school_rounded` | "Learning" | Tonal pill |
| **Mastery: `practising`** | `#D4EEF4` / `#084250` | `#143A44` / `#8FD6E6` | `Icons.autorenew_rounded` | "Practising" | Tonal pill |
| **Mastery: `strong`** | `#E2F4EA` / `#135D38` | `#143625` / `#8CE0B2` | `Icons.verified_rounded` | "Strong" | Tonal pill + border |
| **Mastery: `needsReview`** | `#FCE7D6` / `#6E3304` | `#442309` / `#F7C397` | `Icons.priority_high_rounded` | "Needs review" | Tonal pill + `1.5dp` border |

> **Exam Runner Palette Rule:** During an active timed mock exam, semantic green/red feedback tokens are **not used**. Selected `Vero`/`Falso` buttons use `primaryContainer` + `2dp primary` border + filled check badge (`Icons.radio_button_checked`), keeping the exam visually neutral until submission.

---

### 2.2 Typography Scale (200% Text Scaling & Devanagari Support)

#### Font Stack
- **Latin (Italian & English):** System `Roboto` (Android built-in, zero APK size overhead) with full Italian diacritic support (`à, è, é, ì, ò, ù, ’`).
- **Devanagari (Nepali `ne`):** `Noto Sans Devanagari` (present on Android API 26+ via system font fallback; explicitly specified in `fontFamilyFallback: ['Noto Sans Devanagari', 'Noto Sans']` on all text styles and verified in widget/golden tests with real Nepali strings like `सवारी चल्ने सडकको भाग`, `गोल चोक`, `यसको अर्थ के हो?`). If device testing reveals missing or inconsistent system glyphs on any target emulator/device, bundling a subsetted OFL `NotoSansDevanagari` font asset will be proposed via a dependency issue.
- **Numeric figures:** `FontFeature.tabularFigures()` on exam timer (`MM:SS`), lesson step counts, due counts, and progress metrics so digits never jitter horizontally.

#### Type Scale Tokens

| Token | Base Size | Weight | Line Height (Latin) | Line Height (Devanagari `ne`) | Usage |
|---|---|---|---|---|---|
| `italianPrompt` | `28sp` (compact) / `34sp` (tablet) | `600` (SemiBold) | `1.25` | — | Primary Italian lemma/phrase on discovery & retrieval cards |
| `italianSentence` | `20sp` | `500` (Medium) | `1.40` | — | True/False exam statements, example sentences |
| `headline` | `24sp` | `600` (SemiBold) | `1.30` | `1.45` | Screen headers, lesson complete title, exam pass/fail banner |
| `title` | `18sp` | `600` (SemiBold) | `1.35` | `1.50` | Card headings, feedback sheet verdict, dictionary detail title |
| `bodyLarge` | `16sp` | `400` (Regular) | `1.50` | `1.65` | Explanations, exercise options, definitions, settings labels |
| `bodyMedium` | `15sp` | `400` (Regular) | `1.50` | `1.65` | Secondary descriptions, example translations |
| `labelLarge` | `15sp` | `600` (SemiBold) | `1.30` | `1.45` | Primary buttons, confidence buttons, Vero/Falso buttons |
| `caption` | `13sp` | `500` (Medium) | `1.40` | `1.55` | Badges, helper text, mastery chips, metadata *(never smaller than `13sp`)* |

#### Devanagari & 200% Text Scaling Contract (`TextScaler.linear(2.0)`)
1. **Extra vertical headroom for Devanagari:** When the active locale or text run is Nepali (`ne`), apply the Devanagari line-height multiplier (`+0.15` over Latin) and `TextHeightBehavior(applyHeightToFirstAscent: true, applyHeightToLastDescent: true)` so upper *matras* (`ि ी े ै ं ँ`) and lower *matras* (`ु ू ृ`) never clip inside chips, buttons, or cards.
2. **Zero fixed text container heights:** Never set fixed `height:` on buttons, option tiles, cards, or list rows containing text. Always use `BoxConstraints(minHeight: 48)` (or `56` for primary option cards) with vertical padding (`≥ 12dp`).
3. **Adaptive layout at high text scale (`textScaleFactor >= 1.4`):**
   - Horizontal button rows (e.g., 3 confidence buttons, `Vero`/`Falso`, audio `1.0x`/`0.75x`, Previous/Next) switch from `Row` to `Column` or `Wrap` when text would wrap past 2 lines or overflow `360dp`.
   - Top app bars keep actions concise (icon + tooltip/semantics); long titles wrap up to 2 lines or scroll within the body rather than truncating critically.
   - `image_choice` 2×2 grid collapses to 1 column if caption text + 200% scale exceeds tile width.
   - Bottom `NavigationBar` uses `labelBehavior: NavigationDestinationLabelBehavior.alwaysShow` with short single-word labels; if system scale ≥ 1.6 on `360dp`, switches to scrollable/compact label wrapping with guaranteed zero `RenderFlex` overflow (asserted in widget tests).
4. **Never cap `textScaler`:** Do not clamp `MediaQuery.textScalerOf(context)` below `2.0x`.

---

### 2.3 Spacing, Layout Breakpoints, Radii & Motion

#### Spacing Scale (8dp Rhythm)
- `space1 = 4dp` (inline icon-to-label gap, micro badge padding)
- `space2 = 8dp` (tight vertical stack, chip gap, minimum gap between adjacent interactive controls)
- `space3 = 12dp` (option card spacing, internal compact padding)
- `space4 = 16dp` (standard screen horizontal margin on compact screens, card internal padding)
- `space5 = 24dp` (section breaks, tablet screen margin, feedback sheet top padding)
- `space6 = 32dp` (major block separation, empty-state spacing)

#### Radii & Elevation
- Cards & option tiles: `12dp` radius, `0dp` shadow elevation with `1dp outlineVariant` border (high-contrast crispness on low-end Android screens without murky shadows).
- Bottom sheets (Feedback, Exam Overview, Voice Install Guide): `20dp` top corners, `1dp outlineVariant` top border, drag handle (`32dp × 4dp`) when dismissible (omitted on mandatory feedback sheet).
- Buttons: `12dp` radius (`FilledButton`, `OutlinedButton`); pills/chips: `8dp` or `20dp` radius.

#### Responsive Breakpoints (Golden Test Targets)
| Window Class | Width | Golden Width | Navigation Chrome | Content Layout |
|---|---|---|---|---|
| **Compact (Phone)** | `< 600dp` | `360 × 800dp` | Bottom `NavigationBar` (5 tabs) | Single column, `16dp` side padding |
| **Medium / Tablet** | `600–839dp` | `840 × 1180dp` *(tested at ≥840)* | Left `NavigationRail` | Centered max-width `640dp` for Lesson/Exam; 2-column grids for Home cards & Dictionary options |
| **Expanded (Tablet / Landscape)** | `≥ 840dp` | `840 × 1180dp` | Extended `NavigationRail` | Two-pane Dictionary (list + detail side-by-side); two-column Progress dashboard; centered `680dp` Lesson/Exam workspace |

#### Touch Targets & Motion
- **Touch targets:** Every tappable element (`IconButton`, chip, word token, audio toggle, confidence button, bookmark, undo) has a minimum `48dp × 48dp` interactive hit box (`MaterialTapTargetSize.padded`). Opposing controls (`Vero`/`Falso`, `Need to learn` / `Understand` / `Know well`) maintain `≥ 8dp` separation.
- **Motion:** Standard transition `200ms` (`Curves.easeOutCubic`), quick state change `150ms`. When `MediaQuery.disableAnimationsOf(context)` is `true` **or** the user enables **Reduce motion** in Settings, all route transitions, progress bar animations, sheet slides, and flashcard flips become instant (`Duration.zero` or minimal `50ms` cross-fade).

---

## 3. Global Shell & Cross-Cutting UI Components

### 3.1 App Navigation Shell (`app/lib/ui/shell/`)

- **5 Primary Destinations** (aligned with `docs/PRODUCT.md` and `docs/adr/0001-shared-contracts.md`):
  1. **Learn** (`Icons.route_rounded` / `Icons.menu_book_rounded`) — Home summary + Module/Lesson Path
  2. **Review** (`Icons.style_rounded`) — Due review queue, mistakes, confusion pairs, bookmarks
  3. **Dictionary** (`Icons.search_rounded`) — Visual dictionary search, filters, and detail view
  4. **Exam** (`Icons.assignment_turned_in_rounded`) — Timed Patente B mock simulator & history
  5. **Progress** (`Icons.insights_rounded`) — Recall evidence, mastery breakdown, readiness summary
- **Settings entry point:** Persistent `IconButton` (profile/gear icon, `48dp` target, semantic label `"Settings"`) in the top `AppBar` of every top-level destination.
- **Focused full-screen flows (no bottom nav):** Onboarding, Lesson/Review Player, and Timed Exam Runner hide the navigation shell to eliminate distraction and prevent accidental tab-switch loss.

### 3.2 Shared Components (`app/lib/ui/widgets/`)

1. **`DraftContentBanner` / `DraftBadge`**:
   - Shown whenever `pack.content_status == "draft"` or `concept.status != "approved" && concept.status != "published"`.
   - Compact pill (`"Draft – not reviewed"` / `"ड्राफ्ट – समीक्षा बाँकी"`) on lesson headers, dictionary entries, and practice exam cards; tapping opens a brief explanation dialog stating the content is a study draft pending human language/rule review.
2. **`LocalizedFallbackText`**:
   - Renders text for the user's chosen support locale (`en` or `ne`).
   - If `ne` is selected and the `ne` string is null/empty (for example, `feedback.ne` in current `les_road_01.json`), renders the `en` text paired with a compact `FallbackChip` (`"English (Nepali pending)"` / `"अङ्ग्रेजी (नेपाली अनुवाद बाँकी)"`). Never renders blank space or unlabelled fallback.
3. **`AudioControlBar`**:
   - Interfaces strictly with `SpeechService` (`italianVoices()`, `speak(text, rate: 1.0 | 0.75)`, `stop()`, `status()`).
   - Provides two explicit `48dp`-min buttons: **Listen (`1.0x`)** (`Icons.volume_up_rounded`) and **Slow (`0.75x`)** (`Icons.slow_motion_video_rounded` / speed badge `0.75×`). Tapping while speaking stops playback (`Icons.stop_rounded`).
   - **Offline Voice Missing State:** If `SpeechService.status()` indicates no offline `it-IT` voice is available (and no bundled audio exists for the item), buttons show a clear muted/unavailable state (icon + `"Offline Italian voice unavailable"`) with a prominent `"How to install"` action opening an offline step-by-step Android Settings guide (`Settings → System → Languages → Text-to-speech → Install Italian voice data`) plus a visible text/IPA fallback. Never fails silently.
4. **`ConceptMediaFrame`**:
   - Displays `assets/media/<file>` when present, with semantic `image_alt` in the user's support language (falling back to English with label if Nepali alt is missing).
   - When `image == null` (as in initial CNT-001 before CNT-002 lands), renders a calm, low-visual-noise structured text card showing the Italian term + concept category icon (`Icons.image_not_supported_outlined` + `"Visual diagram pending"` caption) so layout rhythm stays clean without broken image icons.
   - Note: `image_choice` exercises are blocked by `tools/content` validator unless approved/draft image assets exist; if an asset fails to load at runtime, the UI degrades gracefully to an error card with `"Skip visual step"` so the learner is never stuck.
5. **`MasteryChip`**:
   - Renders `MasteryLabel` (`newItem`, `learning`, `practising`, `strong`, `needsReview`) using the paired colour + icon + text tokens from Section 2.1.

---

## 4. Screen List & Detailed Flows

### S1. Onboarding (`app/lib/features/onboarding/`)

**Entry:** First launch (when onboarding flag is unset). Fully offline. Editable later in Settings.  
**Goal:** Configure support language, check offline Italian audio honestly, set a gentle daily goal, and get the learner into Lesson 1 in under 45 seconds.

- **Step 1 — Support Language & Honest Scope:**
  - App title & calm road-horizon mark.
  - One-sentence scope clarity: *"Learn Italian vocabulary and driving theory for the Patente B exam. Independent study app — not affiliated with government authorities; the real exam is in Italian."*
  - Two large radio cards (`minHeight: 64dp`, full width):
    - **English** (`Support explanations in English`)
    - **नेपाली (Nepali)** (`नेपालीमा व्याख्या र सहयोग`) — immediately updates preview copy on screen so Devanagari rendering is visible immediately.
  - Primary CTA: `"Continue"`. Secondary top-right action: `"Skip setup"` (uses selected or default EN + 10 min goal).
- **Step 2 — Offline Italian Voice Check:**
  - Automatically queries `SpeechService.italianVoices()` and `SpeechService.status()`.
  - **Voice found:** Green-checked info card (`Icons.check_circle_rounded`, `"Offline Italian voice ready"`) + `"Test pronunciation"` button speaking `"La strada è lunga."` at `1.0x` and `0.75x`.
  - **Voice missing:** Neutral-warm info card (`Icons.info_rounded`, `"No offline Italian voice detected"`) explaining that study still works with text, plus `"How to install an Italian voice"` sheet and `"Re-check"` button. Never blocks progression.
- **Step 3 — Daily Goal:**
  - Choice cards for daily study target: **5 min (Light)**, **10 min (Recommended)**, **15 min (Steady)**, **20 min (Focused)** — with corresponding new-word guidance (`5 / 8–10 / 15 / 20` items/day).
  - Calm reassurance note: *"Short daily sessions work best. You can rest any day without losing progress."*
  - Primary CTA: `"Start learning"` → persists settings and navigates to **Home (Learn tab)** with Lesson 1 ready.

---

### S2. Home & Learn Path (`app/lib/features/home/`)

**Tab:** `Learn` (Tab 1)  
**Data:** `ContentRepository` (lessons, concepts), `LearningService` / `LearnerStore` (due cards, active session cursor, mastery), last `ExamScore` (optional).

#### Layout (Compact single column; Tablet 2-column top summary + path)
1. **Top Bar:** Greeting / `"Patente Italiano"`, subtle offline readiness chip (if voice missing, small clickable reminder), `Settings` icon button.
2. **Continue / Today Hero Card:**
   - **Active session resume state:** If an unfinished `SessionState` exists (`cursor > 0`), shows `"Resume Lesson 1: La strada e le sue parti"` (`Step X of 28`) + primary `"Resume"` button (no duplicate attempts on resume).
   - **Fresh / Next lesson state:** Shows `"Lesson 1: La strada e le sue parti"` (`The road and its parts` / `सडक र यसका भागहरू`) + `DraftBadge` + primary `"Start lesson"` button.
   - **Today's Goal Strip:** Compact progress indicator (`X / 10 min today` or `X items practised today`), weekly consistency dots (`Mon–Sun`, neutral dot for rest days, checked dot for studied days — no broken-streak warning).
3. **Due Reviews Quick Card** *(shown prominently whenever `dueCount > 0`)*:
   - Displays `"{N} cards due for review"` (tabular figures) + breakdown hint if high-confidence errors exist (`"{M} priority mistakes"`).
   - Action button: `"Review now"` → launches Review Player.
4. **Last Mock Exam Card** *(shown after at least 1 mock exam)*:
   - Shows date, score (`28/30 · 2 errors`), `Passed` / `Not passed` badge (icon + text + colour), and `"View report"` link.
5. **Curriculum Path List:**
   - Grouped by Module (`Module 01 · Road & Environment Nouns`).
   - Each Lesson card displays: Italian title, support-language subtitle, `DraftBadge` (if draft), mastery progress (`X / 8 concepts practised`), prerequisite label (if prerequisites exist, states *"Recommended after Lesson X"* — allows preview/diagnostic access, **no fake locks**).

---

### S3. Review Hub (`app/lib/features/review/`)

**Tab:** `Review` (Tab 2)  
**Data:** `buildQueue(QueueRequest, scheduler)` from `packages/learning`, `LearnerStore.dueCards()`, concept bookmarks, confusion groups.

#### Layout
1. **Due Queue Card (Primary):**
   - Total due count (`due.length`) + counts by `QueueReason` (`Learning steps`, `Priority mistakes` (`misconception`), `Scheduled review`).
   - **Backlog Guard Notice:** When `due.length > 2 * dailyReviewTarget`, displays a calm banner explaining that new cards are paused to keep sessions manageable, with an explicit toggle/link `"Include new cards anyway"` (`allowNewDespiteBacklog: true`).
   - Primary CTA: `"Start review session"` (builds queue of up to 20 items via `buildQueue`).
   - Empty due state: *"All caught up for now. Next review due at [local time/date]."* + button to practise voluntarily below.
2. **Focused Practice Modes:**
   - **Recent mistakes & high-confidence errors** (count badge; targets unresolved lapses / `highConfidenceError`).
   - **Confusion pairs** (e.g., `strada · carreggiata · corsia`; `incrocio · rotatoria`).
   - **Saved / Bookmarked words** (from Dictionary).
   - **Voluntary extra practice** (clearly labelled: *"Extra practice refreshes memory without changing your review schedule"* — passes `voluntaryExtraPractice: true` to `AttemptCommand`).

---

### S4. Lesson & Review Player (`app/lib/features/lesson/`)

**Route:** Full-screen modal route (hides bottom nav). Handles both structured lessons (`les_road_01`, 28 steps) and adaptive review sessions (`QueueItem` list).

#### 4.1 Player Chrome & State Machine
- **Top Bar:**
  - **Exit (`Icons.close_rounded`, `48dp`):** Opens `"Leave session?"` dialog explaining *"Your progress up to step X is saved. You can resume later."* Actions: `"Keep studying"` / `"Save & exit"`.
  - **Progress Bar + Counter:** Linear progress bar + tabular counter (`"5 / 28"`). Semantic label `"Step 5 of 28"`.
  - **Undo (`Icons.undo_rounded`, `48dp`):** Visible and enabled when an active session has an undoable last committed event. Calls `LearningService.undoLast(sessionId)`. On success, restores prior step & card state and announces `"Last answer undone"` via SnackBar + `SemanticsService.announce`. If refused (`reason` returned), disables button and informs user honestly (never deletes history; compensating event only).
- **Draft & Queue Context Strip:**
  - Subtle row below progress bar: `DraftBadge` (when content is draft) + optional `QueueReason` chip during review (`"Learning step"`, `"Priority review"`, `"Let's try again"` for in-session repair items inserted via `insertRepair`).
- **Idempotency & Resume:** Each exercise instance generates a stable `attemptId` (UUID v4) upon step entry and persists it until committed, so crash/restart or double-tap replays safely via `LearningService.recordAttempt`.

#### 4.2 Exercise Views (All 7 Contract Types + Self-Graded Flashcard)

Every exercise screen splits into a scrollable **Prompt & Response** body and a pinned bottom **Action Area** (so keyboard appearance and 200% font scaling never obscure the submit button).

| Exercise Type | Domain Mapping | Prompt Layout | Response Interaction | Notes & Fallbacks |
|---|---|---|---|---|
| **`discover`** | `AttemptMode.discovery`, `NoResponse` | `ConceptMediaFrame` + Italian term with article (`italianPrompt`, e.g., `la strada`) + `AudioControlBar` (`1.0x`/`0.75x`) + support meaning (`road` / `सडक`) + plural (`le strade`) + Italian definition + example sentence (`La strada è lunga.`) & translation + audio | Optional familiarity chips (`New to me` / `Seen before`) — clearly does NOT schedule or count as retrieval. Primary button: `"Got it — continue"`. | Records `EventKind.exposure` only. |
| **`choice`** | `AttemptMode.retrieval`, `ChoiceResponse` | Localized instruction (`What does this mean?` / `यसको अर्थ के हो?`) + Italian prompt (`la strada`) + `AudioControlBar` | 4 full-width option cards (`minHeight: 56dp`) labelled `A`, `B`, `C`, `D`. Single tap selects & enables `"Check"` (or submits on confirm to avoid accidental taps on low-end screens). Secondary text button: `"Show answer"` (`revealedBeforeRecall: true` → `Again`). | Answer hidden until Check/Reveal. Support text in `en` or `ne` (`LocalizedFallbackText`). |
| **`image_choice`** | `AttemptMode.retrieval`, `ChoiceResponse` | Localized instruction + Italian prompt + `AudioControlBar` | 2×2 grid of image cards (`A–D`) with `image_alt` semantics and crisp selection border + badge. Collapses to 1 column at 200% scale if needed. | Never rendered without valid assets (enforced by pack validator; runtime load failure shows graceful skip). |
| **`listen_choice`** | `AttemptMode.retrieval`, `ChoiceResponse` | Localized instruction (`Listen. Which word do you hear?`) + large `AudioControlBar` (`1.0x` primary button + `0.75x` slow button). Auto-plays once on entry unless reduced-audio/muted; `audio_text_it` is **hidden** until feedback. | 4 Italian text option cards (`A–D`), `minHeight: 56dp`. | **Offline TTS missing fallback:** Replaces play prompt with alert card (`"Offline Italian voice unavailable"`) + `"Install guide"` + `"Skip listening step"` (does not penalise learner) or `"Show word instead"` (logged as assisted). |
| **`typed`** | `AttemptMode.retrieval`, `TypedResponse` | Localized prompt (`Write the Italian word for "road".`) + optional policy note if `forgive_articles: true` (*"Include the article if you know it, e.g. la strada"*). | Single-line `TextField` (`autofocus`, `TextInputAction.done`, autocapitalize off, autocorrect off so Android doesn't spoil/mangle Italian spelling). Directly below field: **Italian Accent Bar** (`à`, `è`, `é`, `ì`, `ò`, `ù`, `'`) with `48dp` buttons that insert at cursor. Primary `"Check"` + secondary `"I don't know"`. | Grader normalises Unicode/whitespace/apostrophes deterministically; diagnoses `article`, `accent`, `spelling`, `negation`, `other`. |
| **`true_false`** | `AttemptMode.retrieval`, `TrueFalseResponse` | Localized instruction (`True or false?`) + Italian statement card (`italianSentence`, e.g., `La corsia è tutta la strada.`) + `AudioControlBar` (study mode allows Italian audio). | Two prominent separated cards (`≥ 12dp` gap): **Vero** (True, `Icons.check_circle_outline_rounded`) and **Falso** (False, `Icons.cancel_outlined`). Stacked vertically if `textScale >= 1.5` on `360dp`. | Mirrors Patente B terminology (`Vero` / `Falso`) with support-language sub-label in study mode. |
| **`order`** | `AttemptMode.retrieval`, `OrderResponse` | Localized instruction (`Put the words in order: "The road is long."`) + Answer Tray showing placed tokens in sequence. | Word Bank of shuffled token chips (`minHeight: 48dp`). Tap token to append to tray; tap placed token to return to bank; `"Clear"` button; keyboard/TalkBack users also get explicit `"Move left"` / `"Move right"` / `"Remove"` actions (no drag-only interactions). | Handles `ErrorCategory.wordOrder` + `needsContentReview` gracefully in feedback. |
| **Self-Graded Flashcard** *(Review mode)* | `AttemptMode.retrieval`, `SelfReportResponse` | Front shows ONLY prompt (Italian term + audio OR image OR meaning depending on card `Direction`). Answer hidden. | Primary `"Reveal answer"` button. After reveal: shows full answer, then either **"I forgot"** (`recalled: false` → `Again`) OR the **3 Confidence Buttons** (`recalled: true` → `Hard`/`Good`/`Easy`). Optional horizontal swipe **only after reveal** (left = Need practice, right = Know well; centre button = Understand; disabled during scroll/audio; first-time subtle hint; buttons always visible). | Explicit buttons always work without gestures. |

#### 4.3 Feedback Bottom Sheet & 3 Confidence Buttons

Triggered immediately after submitting or revealing any retrieval step. Anchored to the bottom (scrollable inside up to `85%` viewport height so 200% text never clips).

1. **Verdict Header (Non-Colour Paired):**
   - **Independent Correct:** Green fill + `Icons.check_circle_rounded` + `"Correct"`
   - **Correct with Forgiven Error** (e.g., `errors.contains(ErrorCategory.article)` when `forgiveArticles: true`): Warm amber fill + `Icons.info_rounded` + `"Correct — watch the article"` (shows `"Full form: la strada"`).
   - **Incorrect:** Red fill + `Icons.cancel_rounded` + `"Not quite"` + specific error tag chip (`Article`, `Accent`, `Spelling`, `Negation`, `Word order`, or `Check meaning`). If `needsContentReview == true`, shows gentle note: *"Your word order might be a valid alternative — you can report it for review."*
   - **Skipped / Revealed / Hint Used:** Slate fill + `Icons.visibility_rounded` + `"Answer revealed — we'll review this again"`.
2. **Answer Comparison Block** *(shown on incorrect, skipped, or forgiven error)*:
   - `"Your answer:"` (with subtle strikethrough + icon if wrong)
   - `"Accepted answer:"` (`la strada`, bold) + inline audio replay (`1.0x` / `0.75x`).
3. **Curated Explanation & Contrast:**
   - `LocalizedFallbackText` rendering `step.feedback` in user's support language (e.g., *"'La corsia' is one lane for a single line of vehicles. The carriageway can have several lanes."*).
   - When a learner confuses sibling concepts (e.g., picking `corsia` for `strada`), shows a compact contrast callout comparing the two Italian terms + their meanings (and diagram once CNT-002 lands).
   - Example sentence from the concept + audio replay.
4. **Optional True/False Confusion Diagnostic** *(shown only when `type == "true_false"` and incorrect)*:
   - Compact non-blocking chip row: `"Which part confused you? (optional)"` → `Vocabulary` · `Italian sentence` · `Driving rule` · `Guessed`.
5. **3 Confidence Buttons (Mandatory Retrieval Rating UI):**
   - Heading: `"How well do you know this?"`
   - Three full-width (or 3-up horizontal on wide screens at normal scale, stacked vertically on compact screens at ≥ 1.3× scale) buttons (`minHeight: 48dp`, `≥ 8dp` gap):
     1. **`Need to learn well`** (`Confidence.needToLearn`, icon `Icons.refresh_rounded`, warm tertiary border) → maps to FSRS `Hard` if independently correct.
     2. **`I understand this`** (`Confidence.understand`, icon `Icons.thumb_up_alt_outlined`, primary tonal fill) → maps to FSRS `Good` if independently correct.
     3. **`I know this well`** (`Confidence.knowWell`, icon `Icons.verified_outlined`, success tonal border) → maps to FSRS `Easy` if independently correct.
   - **Override transparency:** When the answer was wrong, skipped, revealed, or hinted, tapping any confidence button still records `confidence` (allowing high-confidence error detection!) while displaying honest micro-copy: *"Scheduled for review again so you can practise it independently."*
   - **Default Continue:** A `"Continue"` button below allows advancing without picking a confidence button (`confidence: null`, which `mapRating` maps to `Good` when independently correct, or `Again` when wrong/assisted). Tapping one of the 3 confidence buttons selects it (or directly commits & advances — recommended: **tap selects & commits with Undo available on the next step**, eliminating double-tap fatigue while keeping Undo 1 tap away).
6. **Utility Footer:** Subtle `"Report issue"` text button (opens lightweight local report dialog: `Bad translation` / `Wrong answer` / `Audio issue` / `Image issue` / `Unclear`, saved locally).

#### 4.4 Mistake Repair & Session Recap
- Any incorrect or assisted step in a lesson/review session schedules an in-session repair copy via `insertRepair(queue, currentIndex, item, gap: 3)` (once per missed item per cycle) so the learner retries after 2–5 intervening items.
- **Session Recap Screen:** Calm completion card (`Icons.task_alt_rounded`), items completed, independent recall count, repaired mistakes count, preview of `"Next review due"`, and primary `"Back to Home"` CTA.

---

### S5. Visual Dictionary (`app/lib/features/dictionary/`)

**Tab:** `Dictionary` (Tab 3)  
**Data:** `ContentRepository` (`concepts`), `LearningService` (`mastery`, card due state), local bookmarks.

#### List View (Left Pane on Tablet ≥ 840dp)
- **Search Bar:** Sticky top input (`hint: "Search Italian, English, or Nepali..."`) with accent-tolerant matching (`normaliseItalian`, so typing `e` finds `è`, `incrocio` finds `l'incrocio`), clear icon (`48dp`).
- **Filter Chips** (horizontally scrollable `SingleChildScrollView` + `Row` or `Wrap`):
  - `All`, `Road parts` (topics), `Nouns` / `Verbs` (POS), `Needs review`, `Saved`.
- **Result Rows (`minHeight: 72dp`):**
  - Left: Thumbnail (`48×48dp` rounded) or structured concept icon when image pending.
  - Center: Italian article + lemma (`la strada`, `title`), support meaning (`road` / `सडक`, `bodyMedium`), `MasteryChip` + `DraftBadge` (compact).
  - Right: Quick audio play button (`48dp`, `1.0x`) + Bookmark toggle (`48dp`).
- **Empty search state:** Clear message + `"Clear filters"` button.

#### Detail View (Push route on Phone; Right Pane on Tablet ≥ 840dp)
1. **Header & Media:** `ConceptMediaFrame` (`16:9` / `4:3`) with localized `image_alt` semantics + Bookmark button + `DraftBadge`.
2. **Lexeme Identity:**
   - Full Italian form (`la strada`, `italianPrompt`), POS badge (`Noun`), Plural (`Plural: le strade`), IPA (when present, clearly labelled).
   - `AudioControlBar` (`1.0x` and `0.75x`).
3. **Meanings & Definitions:**
   - Primary support meaning (EN or NE) + secondary support meaning clearly labelled.
   - Canonical Italian definition (`Via destinata alla circolazione.`) with audio play button.
4. **Example Sentence Card:**
   - Italian example (`La strada è lunga.`) + audio play + support translation (`LocalizedFallbackText`).
5. **Related & Easily Confused Terms:**
   - Interactive chips linking directly to sibling concepts (e.g., from `la strada` → `la carreggiata`, `la corsia`, `il marciapiede`).
6. **Learning Status Card:**
   - Shows per-skill `MasteryChip`s (`Meaning`, `Listening`, `Typing`) and next scheduled due date in local time (or `"Not started yet"`).
   - Secondary CTA: `"Practise this word"` (voluntary extra practice; never inflates scheduling).
   - Footer: Source attribution IDs (e.g., `R24`) + `"Report issue"`.

---

### S6. Exam Simulator (`app/lib/features/exam/`)

**Tab:** `Exam` (Tab 4)  
**Data:** `ExamPolicy` (`30 questions`, `20 min`, `max 3 errors`, `unansweredCountsAsError: true`), `ExamTimer`, `scoreExam`, `examReadiness` from `packages/learning`.

#### 6.1 Exam Hub (Pre-Start)
- **Honest Source Banner:** Clearly states whether the mock uses **Original Practice Questions (Draft)** or an **Authorised Official Bank** (with version/policy ID `patente-b-2026-v1`). Never claims official certification or government affiliation.
- **Rules Summary Card:**
  - `30 Vero/Falso questions` · `20 minutes (no pause)` · `Pass: ≤ 3 errors` · `Italian only — no translations or hints during exam` · `Unanswered questions count as errors`.
- **Primary CTA:** `"Start Timed Mock"` (disabled with clear message if pack has fewer than `policy.questionCount` exam questions in M1, offering a clearly labelled `"Short Practice Quiz"` preview shell so the exam UI is demonstrable in M1 without misrepresenting a full 30-question mock).
- **Recent Mock History:** List of past attempts showing date, score (`27 / 30`), errors (`3`), `Passed` / `Not passed` badge, and tap-to-open report.

#### 6.2 Active Exam Runner (Full-Screen, Neutral UI)
- **Strict Exam Rules:** Italian statements ONLY. No English/Nepali translation toggles, no hints, no AI, no immediate right/wrong feedback, no pause.
- **Persistent Top Bar:**
  - **Timer Pill:** `Icons.timer_outlined` + `MM:SS` (`tabularFigures`), driven by `ExamTimer` persisted UTC deadline (survives app kill/backgrounding). At `≤ 3:00` remaining, switches to warm caution container + `Icons.warning_amber_rounded` + single polite TalkBack announcement (`"3 minutes remaining"`). When timer reaches `00:00`, auto-submits cleanly and opens the Exam Report.
  - **Question Counter:** `"12 / 30"` (`tabularFigures`).
  - **Overview Button:** `"All"` (`Icons.grid_view_rounded`, `48dp`) opening the Question Navigator sheet.
- **Question Workspace (Scrollable, max width `680dp`):**
  - Optional traffic-sign / intersection figure (tappable for pinch-zoom view, with Italian alt text).
  - Italian statement (`20–24sp`, high-contrast card).
  - **Vero / Falso Buttons:** Two equal-width (stacked at ≥1.5× scale on `360dp`) large buttons (`minHeight: 60dp`, `≥ 12dp` gap):
    - `Vero` (`true`)
    - `Falso` (`false`)
    - Selected state uses `primaryContainer` + `2dp primary` border + `Icons.check_circle_rounded` (neutral selection indicator — never green/red). Tapping an already selected option can stay selected or deselect via explicit `"Clear answer"`.
- **Bottom Action Bar:**
  - `Previous` (`Icons.arrow_back_rounded`), `Flag` (`Icons.flag_outlined` / `Icons.flag_rounded` toggle to revisit later), `Next` (`Icons.arrow_forward_rounded`) — on question 30, `Next` becomes `Finish`.
- **Question Navigator Sheet (Modal Bottom Sheet):**
  - 30 numbered tiles (`48×48dp` min) showing 3 distinct states with icons + borders + semantics:
    - Answered (filled primaryContainer + small check icon)
    - Unanswered (outlined surface)
    - Flagged (warm tertiary border + flag icon)
  - Quick filter `"Jump to next unanswered (N)"` + `"Finish & submit"` button.
- **Finish Confirmation Dialog:**
  - Summarises `"Answered: X / 30"`, `"Unanswered: Y (counted as errors)"`, `"Time remaining: MM:SS"`.
  - Actions: `"Continue exam"` (default focus if unanswered > 0) / `"Submit exam"`.

#### 6.3 Post-Submit Exam Report & Review
1. **Outcome Banner:** `Passed` (`Icons.check_circle_rounded`, success tokens) or `Not passed` (`Icons.cancel_rounded`, error tokens), displaying `"Errors: 2 / 3 allowed"`, `"Correct: 28 · Wrong: 2 · Unanswered: 0"`, elapsed time, and `policyId`.
2. **Topic & Error Breakdown:** List of topics covered in the mock with error counts.
3. **Question-by-Question Review** *(only available after submit)*:
   - Filter chips: `All (30)`, `Wrong (2)`, `Unanswered (0)`.
   - Each card expands/opens to show: Italian statement, `"Your answer"` vs `"Correct answer (Vero/Falso)"`, verified rule explanation, optional `"Show unofficial study translation"` toggle (clearly labelled `"Unofficial study translation"`), and optional `"Why was this tricky?"` learner tag (`Vocabulary` / `Italian sentence` / `Driving rule`).

---

### S7. Progress & Readiness (`app/lib/features/progress/`)

**Tab:** `Progress` (Tab 5)  
**Data:** `LearnerStore` events & cards, `masteryOf`, `examReadiness`, `ExamScore` history.

- **Principle:** Show honest evidence. Never conflate completed lessons or time spent with exam readiness.
- **Sections:**
  1. **Overview Strip (2–3 compact cards):**
     - **Due Now:** Count + quick link to Review.
     - **Active This Week:** Days studied (Mon–Sun visual pills with icons, rest days neutral) + total active minutes.
     - **Delayed Recall:** % independent recall on cards reviewed `≥ 24h` after prior exposure (or `"Complete reviews on another day to see delayed recall"` empty state).
  2. **Mastery Distribution:**
     - Segmented horizontal bar + accessible legend/table listing exact counts for each `MasteryLabel` (`Strong`, `Practising`, `Learning`, `Needs review`, `New`) with icons and labels (never relying on bar colours alone).
     - Info tooltip explaining the `Strong` bar (`≥ 3 independent correct reviews across ≥ 2 days, including ≥ 24h spacing, no recent lapse, recall ≥ 90%`).
  3. **Skills Breakdown:**
     - Rows for `Meaning recall`, `Listening`, `Production (typing)`, `Image recognition`, `Context usage`, `Rule understanding` showing count practised & accuracy.
  4. **Recurring Errors:**
     - Top diagnosed `ErrorCategory` items (`Article`, `Accent`, `Spelling`, `Negation`, `Word order`) + high-confidence misconceptions count, with `"Practise weak items"` button.
  5. **Exam Readiness Card:**
     - Displays heuristic progress toward `examReadiness` (`X / 5 recent full timed mocks passed with ≤ 3 errors`) + syllabus topic coverage.
     - Explicit disclaimer text: *"Readiness is a study estimate based on your recent unseen timed mocks, not a guarantee of passing the official exam."*

---

### S8. Settings (`app/lib/features/settings/`)

**Entry:** Top-bar gear/profile icon from any primary tab.

| Section | Controls & Behaviour |
|---|---|
| **Language & Study** | Support language (`English` / `नेपाली` — updates UI immediately), Daily goal (`5 / 10 / 15 / 20 min`), Backlog new-card cap preference (`Pause new cards when overdue > 2× daily goal`). |
| **Pronunciation & Audio** | Default playback speed (`1.0x` / `0.75x`), Offline Italian voice status (`Ready` / `Not installed`) + `"Test voice"` + `"How to install an offline Italian voice"` guide. |
| **Accessibility** | High contrast mode (`Follow system` / `On` / `Off`), Reduce motion (`Follow system` / `On` / `Off`), Text size note showing current system scale (e.g., `"System font scale: 150%"`) and shortcut note for Android Display Size & Text settings. |
| **Content & Attribution** | Installed pack info (`pack_id`, `version`, `content_status`), Draft status explanation, Open-source licenses & content attributions, View/Export local issue reports. |
| **Data & Privacy** | Clear offline guarantee (`"100% offline — no account, no cloud sync, no ads or tracking"`), **Export progress (JSON)** (confirmation dialog warns export may contain typed Italian answers), **Import progress (JSON)** (validates schema before applying), **Reset all learning progress** (two-step confirmation requiring explicit confirmation tap; never resets silently). |

---

## 5. Localisation (`app/l10n/`) & Accessibility Engineering Contract

### 5.1 ARB Files & String Rules
- All UI strings live in Flutter ARB files under `app/l10n/`:
  - `app_en.arb` (template locale)
  - `app_it.arb` (Italian UI strings + canonical exam chrome)
  - `app_ne.arb` (Nepali UI strings in natural Devanagari)
- Never hardcode user-visible strings inside widgets (except canonical Italian exam markers `Vero` / `Falso` where exam-authentic labels are required, still stored as ARB keys for consistency).
- Content strings (vocabulary meanings, lesson prompts, feedback) come from `ContentRepository` (`pack.json`), rendered via `LocalizedFallbackText` when a Nepali field is absent.

### 5.2 Semantics & Keyboard Navigation Checklist (Enforced per Screen)
- **Semantics labels:** Every icon-only button (`Undo`, `Exit`, `Settings`, `Bookmark`, `Audio 1.0x`, `Audio 0.75x`, `Flag`), progress indicator, mastery badge, and exam navigator tile has an explicit localized `Semantics(label: ...)` and appropriate `button: true` / `selected: true` / `header: true` flags.
- **Live regions:** Feedback sheet verdicts, Undo confirmations, and the Exam 3-minute timer warning use `Semantics(liveRegion: true)` or `SemanticsService.announce`.
- **Focus order & keyboard traversal:** Logical top-to-bottom `FocusTraversalGroup` on every screen; all exercises (including `order` token assembly and flashcard rating) are 100% completable via hardware keyboard / TalkBack without swipe or drag gestures.
- **No colour-only feedback:** Every green/red/amber state passes a visual + semantics review confirming icon + text + border cues.

---

## 6. Implementation Roadmap & File Map (AG-001 → AG-004)

Once Codex's `COD-001` scaffold merges into `main`, Antigravity will rebase and deliver four focused PRs strictly within owned paths (`app/lib/ui/`, `app/lib/features/`, `app/l10n/`, and `app/test/`):

| PR / Issue | Scope | Paths |
|---|---|---|
| **AG-001** | Design tokens, Light/Dark/High-Contrast `ThemeData`, Devanagari typography helpers, shared widgets (`DraftBadge`, `LocalizedFallbackText`, `AudioControlBar`, `ConceptMediaFrame`, `MasteryChip`), responsive BottomNav / NavigationRail shell, base ARB files (`en`/`it`/`ne`), golden & 200%-scale tests. | `app/lib/ui/**`, `app/l10n/**`, `app/test/ui/**` |
| **AG-002** | Onboarding (EN/NE selection, offline voice check, daily goal) + Home / Learn Path (today's goal, due count, resume card, Lesson 1 path) + Settings screen. | `app/lib/features/onboarding/**`, `app/lib/features/home/**`, `app/lib/features/settings/**`, `app/test/features/**` |
| **AG-003** | Lesson & Review Player (all 7 exercise modes + self-graded flashcard, Feedback bottom sheet, 3 confidence buttons, Undo, in-session repair, Session Recap) wired against `LearningService` & `InMemoryLearnerStore` fake (`package:learning/testing.dart`) until COD-002/COD-004 land. | `app/lib/features/lesson/**`, `app/lib/features/review/**`, `app/test/features/lesson/**` |
| **AG-004** | Dictionary (search, filters, list + detail, audio, confusion links), Progress dashboard (`masteryOf`, delayed recall, readiness disclaimer), and Exam UI shell (Hub, neutral timed runner with `ExamTimer` & `Vero`/`Falso`, post-submit report & review). | `app/lib/features/dictionary/**`, `app/lib/features/progress/**`, `app/lib/features/exam/**`, `app/test/features/**` |

### Required Automated Verification (for AG-001..AG-004)
- **Widget tests** per screen covering happy path, error states, missing audio voice, missing image, missing Nepali fallback, undo, and exit/resume.
- **Accessibility tests** asserting `meetsGuideline(androidTapTargetGuideline)` (`48dp`), `meetsGuideline(labeledTapTargetGuideline)`, `meetsGuideline(textContrastGuideline)`, and zero `RenderFlex` overflow at `TextScaler.linear(2.0)` in both `en` and `ne`.
- **Golden tests** at compact phone (`360 × 800dp`) and tablet (`840 × 1180dp`) widths in Light, Dark, and High-Contrast modes, including Devanagari strings.
