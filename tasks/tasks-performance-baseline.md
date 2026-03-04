## Relevant Files

- macos/Features/Dictation/ - Feature UI/state surface for Performance Baseline.
- macos/Core/ - Core service logic for Latency/CPU/memory instrumentation and tuning.
- tests/unit/PerformanceBaselineTests.swift - Unit tests for core logic and state transitions.
- tests/integration/PerformanceBaselineIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification (v1) and behavior alignment.

### Notes

- This task file is generated from tasks/prd-performance-baseline.md.
- Release scope target: v1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

### Implementation Notes

- Added runtime baseline instrumentation for first-partial latency p50/p95 plus local CPU/memory sampling.
- Added persisted performance profile setting (`balanced`, `lowLatency`, `efficiency`) via `AppConfig` + `config.update`.
- Added profile-aware partial-event/diagnostics emission tuning while preserving transcript state.
- Added user-facing baseline state surface (`idle`, `evaluating`, `healthy`, `warning`, `critical`) in Dictation and Settings.
- Kept protocol additive-only with `config.update.patch.performanceProfile`.
- Added unit and integration tests covering healthy path, critical path, persistence, and no transcript loss during recovery.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch (for example: git checkout -b feature/performance-baseline)

- [x] 1.0 Review PRD and lock acceptance criteria for Performance Baseline
  - [x] 1.1 Read tasks/prd-performance-baseline.md and copy acceptance criteria into implementation notes.
  - [x] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1).
  - [x] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [x] 2.0 Implement core Performance Baseline behavior in macOS modules
  - [x] 2.1 Add/modify core services under macos/Core for Latency/CPU/memory instrumentation and tuning.
  - [x] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [x] 2.3 Add state persistence/config handling needed for this feature.

- [x] 3.0 Integrate UI/UX states and user-facing controls for Performance Baseline
  - [x] 3.1 Implement SwiftUI states/components in macos/Features/Dictation/.
  - [x] 3.2 Add user feedback for active, success, and error states.
  - [x] 3.3 Validate keyboard accessibility and VoiceOver labels for new controls.

- [x] 4.0 Add unit/integration coverage and failure-path handling
  - [x] 4.1 Add unit tests for feature logic, edge conditions, and state transitions.
  - [x] 4.2 Add integration tests covering the primary flow and at least one failure/recovery path.
  - [x] 4.3 Verify transcript preservation/no data loss behaviors where applicable.

- [x] 5.0 Validate against performance/privacy guardrails and update docs
  - [x] 5.1 Run feature QA checklist and confirm expected behavior in target apps.
  - [x] 5.2 Check performance/privacy expectations against AGENTS.md and docs/architecture.md.
  - [x] 5.3 Update docs and task checkboxes to reflect final implementation state.
