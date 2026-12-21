# Shared collaboration protocol — all four agents

> **Owner update 2026-12-21:** roles, layout, toolchain and contracts are now fixed by `docs/adr/0001-shared-contracts.md`, which overrides this file where they conflict. Claude is the integrator (reviews and merges every PR) and also covers content/data QA until a fourth agent joins. The repository is public. `main` is protected: pull requests only. Issue board: `docs/issues/M1-board.md`. Kickoff prompts: `docs/kickoff/`.

## Authority and ownership
Product owner has final approval. Codex is proposed technical integrator; Claude owns learning domain and tests; Antigravity owns UI and accessibility; Muse (fourth agent, exact tooling to confirm) owns content/data QA. These are working assignments, not evidence that agents have been connected. If any agent cannot use Git, it supplies patches and handoff notes to integrator; never pretend shared memory exists.

Read README, all docs, your agent brief, current Git status, latest commits, issue board and ADRs before coding. Do not reuse the Nepali keyboard project repository. Owner provides a fresh path and remote. No force push, no direct pushes to main, no destructive cleanup, no secrets, no unapproved new dependency or public release. The owner approves permission changes, external uploads and license decisions.

## Repository structure (proposed)
```
app/                 Flutter Android application
  lib/core/          integration / DI (Codex)
  lib/features/      screens (Antigravity)
packages/learning/   pure Dart scheduler/grader (Claude)
packages/local_tutor/ native AI adapter (Codex, after M3)
content/             draft/approved data and asset manifests (Muse)
schemas/             shared versioned contracts (integrator approval)
tools/content/       import, validate, build packs (Muse)
docs/adr/            accepted decisions (review all)
docs/handoffs/       one file per agent per task
.github/workflows/   CI (Codex)
```
Tests live alongside owned code; shared files (pubspec, schema, CI, app router) require integrator coordination. Agent owns path, not unilateral architectural decisions. Contract-first PR must merge before dependent branches. Each agent may propose changes outside area via issue, not edits without approval.

## Git setup (owner runs in fresh project; replace placeholders)
```
cd /path/to/new/patente-italiano
# If not already a repo:
git init -b main
# Copy this package into root; inspect status and exclude secrets.
git add README.md AGENTS.md docs agents schemas content
git commit -m "docs: establish product blueprint and agent contracts"
# If remote created by owner, set it and push initial commit.
# Once main baseline exists, create separate worktrees from main:
git worktree add ../patente-codex -b agent/codex-bootstrap main
git worktree add ../patente-claude -b agent/claude-learning main
git worktree add ../patente-antigravity -b agent/antigravity-ui main
git worktree add ../patente-muse -b agent/muse-content main
```
Do not put all agents in the same working directory. Worktrees share Git history, not uncommitted changes. One issue per feature (e.g. ENG-001). Claim issue with owner, paths, acceptance and dependencies. Rebase or merge updated main per project policy; resolve only owned conflicts, ask integrator for shared conflicts. Never overwrite another agent's uncommitted work. Use pull requests with scope, tests, screenshots where relevant, migration notes, sources and risks. Codex reviews merge readiness; owner or authorized integrator merges after CI and independent review. Protect main if remote supports it.

## Progress and handoff
At meaningful checkpoints or roughly every 2–3 minutes of active work where agent tooling supports it, append to own `docs/handoffs/<agent>-<issue>.md`: UTC time, issue, branch, commit/base SHA, done, files changed, commands/results, next, blockers, decisions, dependencies. Do not make fake updates or commit incomplete broken code merely to satisfy timing. Commit small coherent changes with conventional messages (`feat(learning): ...`, `test(content): ...`). Push branch after passing local checks if remote and permission available; never claim push without result. Update issue and handoff before context window ends or tool limit approaches. Incoming agent reads latest handoff and checks Git; no reliance on verbal history. If taking over, owner reassigns issue, original agent stops editing, new agent uses a separate branch/worktree from last known commit. Record unfinished diff or patch safely; do not reset another branch.

Handoff template:
```
# ISSUE / agent / UTC
Base SHA:
Branch / latest commit:
Status: planned | active | blocked | review | done
Completed:
Files owned/changed:
Tests run (exact commands + outcomes):
Remaining work:
Known limitations / decisions needing approval:
Next agent instructions:
```

## Quality gate
Before PR: formatter, static analysis, tests for changed package, schema/content validator, no secrets, docs updated, correct scope. Integrator runs `flutter analyze`, `flutter test`, package tests, content tests and Android debug build once toolchain exists. Commands and paths depend on actual scaffold; record errors honestly. Tests failing → no merge except documented owner-approved nonfunctional draft PR. Never label unreviewed content approved or fabricate test results. Release criteria are in docs/DELIVERY.md.

## Shared kickoff prompt (paste to each agent with its own brief)
You are one member of a four-agent team building Patente Italiano. Read AGENTS.md, README.md, docs and your assigned agent file. Use only your own Git worktree. Inspect repo and latest handoffs. First propose a small issue plan and identify dependencies; implement only assigned scope after contracts are approved. Run tests, commit coherent increments, and update your own handoff log at checkpoints. No main edits, force pushes, secret exposure, competitor scraping or unsourced legal answers. When blocked or near context limit, leave a reproducible handoff. Core must work offline without AI. Report actual outcomes and remaining work; do not silently expand scope.
