# Implementation Sequence

## 1. Purpose
Define the recommended build order for all feature PRDs/task files, based on dependency risk and delivery impact.

## 2. Sequencing Principles
- Build foundations first (permissions, lifecycle, protocol-safe flow).
- Ship the full core loop before enhancements.
- Keep privacy/performance checks continuous, not end-only.
- Parallelize low-coupling work streams.

## 3. Dependency Order (High Level)
1. Project setup and bootstrap
2. Session + permission foundations
3. Core speech/transcript loop
4. Insertion reliability
5. Settings/diagnostics/privacy
6. Performance hardening
7. v1.1 productivity enhancements
8. later exploratory features

## 4. v1 Execution Plan (4-6 weeks)

### Phase 0: Bootstrap (Week 0-1)
- `tasks-project-setup.md`

Exit criteria:
- Repository structure, tooling, CI, and baseline app shell are ready.
- Contributors can run build/test without setup ambiguity.

### Phase A: Foundation (Week 1)
- `tasks-session-lifecycle-guardrails.md`
- `tasks-permission-onboarding-recovery.md`
- `tasks-error-event-pipeline.md`

Exit criteria:
- Stable single active dictation session.
- Permission states and recovery paths functioning.
- Structured errors visible in UI and logs.

### Phase B: Core Dictation Loop (Week 1-2)
- `tasks-hold-to-talk-dictation.md`
- `tasks-real-time-partial-transcription.md`
- `tasks-final-transcript-commit.md`
- `tasks-on-device-recognition-preference.md`

Exit criteria:
- Trigger -> partial -> final flow works end-to-end.
- On-device preference and fallback behavior validated.

### Phase C: Insertion Reliability (Week 2-3)
- `tasks-accessibility-first-insertion.md`
- `tasks-fallback-insertion-path.md`

Exit criteria:
- Primary insertion path reliable in target apps.
- No transcript loss on failure.

### Phase D: Configuration + Privacy (Week 3-4)
- `tasks-configurable-settings.md`
- `tasks-local-diagnostics.md`
- `tasks-privacy-and-retention-baseline.md`
- `tasks-menu-bar-recent-snippets.md`

Exit criteria:
- Settings persist across restarts.
- Local diagnostics available.
- Retention policies enforced.

### Phase E: Performance Hardening + Release Prep (Week 4-6)
- `tasks-performance-baseline.md`
- Regression pass on all v1 task files

Exit criteria:
- p50/p95 latency and resource budgets meet guardrails.
- v1 UX recovery and reliability metrics pass.

## 5. Parallel Work Lanes

### Lane 1 (Core Runtime)
- Session, speech pipeline, transcript, on-device mode, performance.

### Lane 2 (UI/UX)
- Hold-to-talk surface states, permission UX, settings, diagnostics UI.

### Lane 3 (Reliability/QA)
- Insertion fallback matrix, integration tests, retention and regression checks.

## 6. v1.1 Sequence
Start only after v1 stabilization:
1. `tasks-quick-entry-panel.md`
2. `tasks-post-insert-undo.md`
3. `tasks-recovery-keyboard-shortcuts.md`

## 7. Later Sequence (Exploratory)
1. `tasks-confidence-based-highlighting.md`
2. `tasks-adaptive-trigger-coaching.md`
3. `tasks-optional-hands-free-mode.md`

## 8. Order Constraints
- Do not begin `v1.1` before all v1 exit criteria pass.
- Do not begin `optional-hands-free-mode` before core lifecycle and recovery flows are mature.
- Any protocol changes must be reflected in `docs/protocol.md` before merging feature work.

## 9. Execution Checkpoints
- Checkpoint 1: Foundation complete
- Checkpoint 2: Core dictation loop complete
- Checkpoint 3: Insertion reliability complete
- Checkpoint 4: v1 release readiness complete
