## Relevant Files

- macos/Features/Dictation/ - Feature UI/state surface for Confidence-Based Highlighting.
- macos/Core/ - Core service logic for Confidence metadata mapping to UI spans.
- tests/unit/ConfidenceBasedHighlightingTests.swift - Unit tests for core logic and state transitions.
- tests/integration/ConfidenceBasedHighlightingIntegrationTests.swift - Integration coverage for happy path and recovery path.
- docs/protocol.md - Command/event contract updates if message behavior changes.
- docs/features.md - Scope verification and behavior alignment.

### Notes

- This task file is generated from tasks/prd-confidence-based-highlighting.md.
- Release scope target: v1.1.
- Keep implementation aligned with docs/architecture.md and docs/ui-ux.md.

### Implementation Notes

- Added `TranscriptConfidenceSpan`, `ConfidenceHighlightingState`, and `ConfidenceHighlightingResolver` in `macos/Core/Models`.
- Added confidence metadata speech callback protocol and wired `NativeSpeechService`/`StubSpeechService` to emit word-level spans.
- Extended protocol payloads with optional `lowConfidenceSpans` on `transcript.partial` and `transcript.final`.
- Added persisted config toggle (`confidenceHighlightingEnabled`) and AppContainer state/messages for active, success, disabled, and failure paths.
- Added confidence-aware rendering and accessibility labels in Dictation + menu-bar views, with highlighted low-confidence words.
- Added unit/integration tests for normal flow, fallback confidence flow, invalid metadata recovery, and no-transcript-loss behavior.
- Updated docs (`protocol`, `features`, `architecture`, `ui-ux`, `user-flow`) to reflect shipped behavior.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing - [ ] to - [x].
Update this file after each sub-task completion.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch (for example: git checkout -b feature/confidence-based-highlighting)

- [x] 1.0 Review PRD and lock acceptance criteria for Confidence-Based Highlighting
  - [x] 1.1 Read tasks/prd-confidence-based-highlighting.md and copy acceptance criteria into implementation notes.
  - [x] 1.2 Confirm in-scope and out-of-scope behavior against docs/features.md (v1.1).
  - [x] 1.3 Identify protocol, UX, and architecture dependencies before coding.

- [x] 2.0 Implement core Confidence-Based Highlighting behavior in macOS modules
  - [x] 2.1 Add/modify core services under macos/Core for Confidence metadata mapping to UI spans.
  - [x] 2.2 Wire command/event interactions to follow docs/protocol.md where applicable.
  - [x] 2.3 Add state persistence/config handling needed for this feature.

- [x] 3.0 Integrate UI/UX states and user-facing controls for Confidence-Based Highlighting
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
