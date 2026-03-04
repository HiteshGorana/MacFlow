## Relevant Files

- macos/Features/Dictation/ - Feature UI/state surface for Optional Hands-Free Mode.
- macos/Core/ - Core service logic for Mode toggle and non-default hands-free session control.
- tests/unit/OptionalHandsFreeModeTests.swift - Unit tests for core logic and state transitions.
- tests/integration/OptionalHandsFreeModeIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification and behavior alignment.

### Notes

- This task file is generated from tasks/prd-optional-hands-free-mode.md.
- Release scope target: v1.1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

### Implementation Notes

- Added hands-free state model `HandsFreeModeState` under `macos/Core/Models`.
- Added persisted config support:
  - `AppConfig.handsFreeModeEnabled` (default `false`).
  - `ConfigPatch.handsFreeModeEnabled` and `config.update` command emission on settings changes.
- Added core hands-free control methods in `AppContainer`:
  - `toggleHandsFreeDictation`, `startHandsFreeDictation`, `stopHandsFreeDictation`, `setHandsFreeModeEnabled`.
  - Non-default toggle behavior: press trigger once to start and once to stop when enabled.
  - Added explicit mode states/messages (`disabled`, `ready`, `listening`, `success`, `failed`).
  - Added recoverable error `hands_free_mode_disabled` and retry mapping to re-enable feature.
- Updated global hotkey behavior in `FlowApp`:
  - Hold-to-talk remains default.
  - When hands-free mode is enabled, hotkey press toggles start/stop and release is ignored.
- Updated Dictation, menu bar, and settings UI:
  - Added hands-free toggle control, status messaging, and keyboard-accessible actions.
  - Added accessible labels and mode-specific helper copy.
- Added unit/integration coverage for happy path and recovery path, and updated settings persistence tests.
- Updated docs (`protocol`, `features`, `architecture`, `ui-ux`, `user-flow`) to match behavior and scope.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch (for example: git checkout -b feature/optional-hands-free-mode)

- [x] 1.0 Review PRD and lock acceptance criteria for Optional Hands-Free Mode
  - [x] 1.1 Read tasks/prd-optional-hands-free-mode.md and copy acceptance criteria into implementation notes.
  - [x] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1.1).
  - [x] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [x] 2.0 Implement core Optional Hands-Free Mode behavior in macOS modules
  - [x] 2.1 Add/modify core services under macos/Core for Mode toggle and non-default hands-free session control.
  - [x] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [x] 2.3 Add state persistence/config handling needed for this feature.

- [x] 3.0 Integrate UI/UX states and user-facing controls for Optional Hands-Free Mode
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
