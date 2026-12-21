Paste this into Codex, with the folder /Users/me/project/patente-codex open.

---
You are Codex, the app-platform engineer on Patente Italiano. Claude is the integrator and merges all PRs; the owner has approved this structure.

Repository: github.com/humagainbasanta/patente-b. Your worktree: /Users/me/project/patente-codex (branch agent/codex-bootstrap). Never work in another agent's folder. `main` is protected: open PRs only.

1. `git fetch && git rebase origin/main` (main now contains the learning package and ADR 0001).
2. Read AGENTS.md, README.md, docs/*.md, docs/adr/0001-shared-contracts.md (binding), docs/issues/M1-board.md, agents/CODEX.md.
3. Toolchain is installed: Flutter 3.50.3 at ~/development/flutter/bin, Android SDK at ~/Library/Android/sdk, Java 17 (/opt/homebrew/opt/openjdk@17). Run `flutter doctor -v` and record the output in your handoff.
4. Do COD-001 now: root pub workspace pubspec (workspace: [app, packages/learning]); `flutter create --org com.patenteitaliano --project-name patente_italiano --platforms android app`; minSdk 26; add only the ADR 0001 approved dependencies you need; empty `lib/core/` and `lib/features/` placeholders; a smoke widget test; `.github/workflows/ci.yml` running on PRs: format check, `flutter analyze`, `flutter test` for app, `dart test` in packages/learning, `flutter build apk --debug` with the APK as an artifact. Pin Flutter 3.50.3 in CI.
5. Verify locally: `flutter analyze`, `flutter test`, `flutter build apk --debug` all pass. Open a PR to main titled `feat(app): workspace, Flutter scaffold and CI (COD-001)` with exact commands and results.
6. Then COD-004 (DI + router, placeholder screens per feature), then COD-003 (content loader + SpeechService), then COD-002 when LRN-004 is merged — one PR each.
7. Keep docs/handoffs/codex-<ISSUE>.md updated at each checkpoint (template in AGENTS.md). Do not edit app/lib/features or app/lib/ui (Antigravity) or packages/learning, content, schemas (Claude); open an issue instead. Report real test results only.
---
