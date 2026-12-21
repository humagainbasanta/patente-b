# LRN-005 / Claude / 2026-12-21 UTC
Base SHA: main after PR #3. Branch: agent/claude-lrn-005. Status: review.

Completed: `buildQueue(QueueRequest, Scheduler)` (pure, deterministic) and `insertRepair`.
- Order: learning/relearning steps + unresolved high-confidence errors → reviews (starvation guard reserves `starvationShare` of review slots for the oldest due; rest by lowest predicted recall, then importance, then due; interleaved by topic) → new cards in curriculum order with prerequisites met → backfill with reviews.
- 70/30 review/new when both exist (`newShare`), new fills the queue when little is due; no new cards when due > 2 × `dailyReviewTarget` unless `allowNewDespiteBacklog`.
- One card per concept per queue; `buriedConceptIds` skipped (sibling bury).
- Final mix: urgent first, then two reviews per new card. `insertRepair` re-asks a missed item after `gap` (default 3) items.
All thresholds are pilot heuristics, not research constants.

Tests: `dart analyze --fatal-infos` clean; `dart test` +106 passed (13 new).
For Antigravity/Codex: the app builds `DueCandidate`s from `LearnerStore.dueCards` joined with content (concept/topic), and `NewCandidate`s from lesson order.
