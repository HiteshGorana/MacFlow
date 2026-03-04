## Relevant Files

- macos/Features/Permissions/ - Feature UI/state surface for Recovery Keyboard Shortcuts.
- macos/Core/ - Core service logic for Error-state shortcut routing and actions.
- tests/unit/RecoveryKeyboardShortcutsTests.swift - Unit tests for core logic and state transitions.
- tests/integration/RecoveryKeyboardShortcutsIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification (v1.1) and behavior alignment.

### Notes

- This task file is generated from tasks/prd-recovery-keyboard-shortcuts.md.
- Release scope target: v1.1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

### Implementation Notes

- Acceptance criteria locked from PRD: keyboard recovery actions for retry/copy/settings, clear failure state UX, no transcript loss, and coverage for success/failure paths.
- Added recovery action routing in `AppContainer`:
  - `copyRecoveryTranscriptToClipboard()` for shortcut-driven transcript copy from fallback buffer or last transcript.
  - `openRecoverySettings()` for shortcut-driven settings recovery (opens missing permission target when available).
- Kept transcript-preservation behavior in all recovery shortcut paths.
- Added recovery keyboard actions in Permissions error panel:
  - `Retry Recovery` -> `cmd+shift+e`
  - `Copy Transcript` -> `cmd+shift+c`
  - `Open Settings` -> `cmd+shift+o`
- Added unit and integration tests for:
  - insertion-failure copy shortcut recovery
  - copy failure path
  - permission-error settings shortcut recovery
- Scope and architecture alignment validated against `docs/features.md` v1.1 and `docs/architecture.md`.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch (for example: git checkout -b feature/recovery-keyboard-shortcuts)

- [x] 1.0 Review PRD and lock acceptance criteria for Recovery Keyboard Shortcuts
  - [x] 1.1 Read tasks/prd-recovery-keyboard-shortcuts.md and copy acceptance criteria into implementation notes.
  - [x] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1.1).
  - [x] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [x] 2.0 Implement core Recovery Keyboard Shortcuts behavior in macOS modules
  - [x] 2.1 Add/modify core services under macos/Core for Error-state shortcut routing and actions.
  - [x] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [x] 2.3 Add state persistence/config handling needed for this feature.

- [x] 3.0 Integrate UI/UX states and user-facing controls for Recovery Keyboard Shortcuts
  - [x] 3.1 Implement SwiftUI states/components in macos/Features/Permissions/.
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
