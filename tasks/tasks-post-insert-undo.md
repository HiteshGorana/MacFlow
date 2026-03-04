## Relevant Files

- macos/Features/Insertion/ - Feature UI/state surface for Post-Insert Undo.
- macos/Core/ - Core service logic for Undo window and reverse-insertion action.
- tests/unit/PostInsertUndoTests.swift - Unit tests for core logic and state transitions.
- tests/integration/PostInsertUndoIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification (v1.1) and behavior alignment.

### Notes

- This task file is generated from tasks/prd-post-insert-undo.md.
- Release scope target: v1.1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

### Implementation Notes

- Acceptance criteria locked from PRD: short-window undo behavior, clear UI states, protocol/config alignment, no transcript loss, and test coverage for normal/failure paths.
- Implemented core undo state model and AppContainer orchestration with a default 5-second undo window (`available`, `inProgress`, `success`, `expired`, `failed`).
- Added persisted settings support (`postInsertUndoEnabled`) through `AppConfig` + `ConfigPatch` with runtime save-state feedback.
- Wired recoverable error handling via `FlowErrorCode.postInsertUndoFailed` and `retryLastRecoverableError()`.
- Extended insertion services with `UndoableInsertionService`; native path uses Cmd+Z shortcut dispatch for focused/target app.
- Integrated SwiftUI insertion surface controls: enable toggle, undo status pill, undo action button, refresh action, and VoiceOver labels.
- Ensured transcript preservation and state continuity on undo failure/expiry.
- Added unit and integration coverage for happy path, expiry edge case, settings persistence, and failure->retry recovery path.
- Updated docs (`protocol.md`, `features.md`, `architecture.md`) to reflect implemented behavior.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch (for example: git checkout -b feature/post-insert-undo)

- [x] 1.0 Review PRD and lock acceptance criteria for Post-Insert Undo
  - [x] 1.1 Read tasks/prd-post-insert-undo.md and copy acceptance criteria into implementation notes.
  - [x] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1.1).
  - [x] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [x] 2.0 Implement core Post-Insert Undo behavior in macOS modules
  - [x] 2.1 Add/modify core services under macos/Core for Undo window and reverse-insertion action.
  - [x] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [x] 2.3 Add state persistence/config handling needed for this feature.

- [x] 3.0 Integrate UI/UX states and user-facing controls for Post-Insert Undo
  - [x] 3.1 Implement SwiftUI states/components in macos/Features/Insertion/.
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
