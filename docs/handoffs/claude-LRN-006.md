# LRN-006 / Claude / 2026-12-21 UTC
Branch: agent/claude-lrn-006 (from main after PR #4). Status: review.

Completed:
- `masteryOf(state, events, now, scheduler, {localOffset})` → New / Learning / Practising / Strong / Needs review. Counts only scored, non-undone events. Strong = ≥3 independent correct on ≥2 local days, one ≥24 h after the previous event, no unresolved lapse, predicted recall ≥ 0.90. Needs review = relearning or last scored rating Again.
- `ExamPolicy` (30 questions, ≤3 errors, 20 min, unanswered = error; versioned id), `scoreExam` (wrong and unanswered reported separately), `ExamTimer` (persisted UTC deadline, no pause, clamps clock moved backwards), `examReadiness` (last 5 mocks passed; heuristic, not a guarantee).

Decisions: extra practice never counts towards Strong (conservative). Day boundary uses an injected local offset from the app.
Tests: analyze clean; `dart test` +123 passed (17 new, incl. 3-vs-4 error boundary).
This completes the M1 domain scope (LRN-001…006). Next for Claude: CNT-001 content pack + Lesson 1, integration and reviews.
