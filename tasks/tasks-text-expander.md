## Relevant Files

- `macos/Core/Models/TextExpanderModels.swift` - Core domain models for snippets, triggers, filters, and expansion states.
- `macos/Core/Models/AppConfig.swift` - Persist text expander feature flags/defaults.
- `macos/Core/Models/ProtocolModels.swift` - Optional protocol patches/events if command/event contract changes are required.
- `macos/Core/AppContainer.swift` - Feature orchestration, runtime state, snippet CRUD, and settings persistence wiring.
- `macos/Core/Protocols/ServiceProtocols.swift` - Protocols for input monitoring and text expansion services.
- `macos/Core/Services/TextExpanderStore.swift` - Local JSON-backed snippet persistence service.
- `macos/Core/Services/NativeTextInputMonitorService.swift` - Global input monitoring for typed trigger detection.
- `macos/Core/Services/TextExpansionEngine.swift` - Trigger matching and boundary validation logic.
- `macos/Core/Services/NativeInsertionService.swift` - Reuse insertion/fallback pathways for replacement writes.
- `macos/Features/Settings/SettingsRootView.swift` - Add Text Expander tab entry and navigation.
- `macos/Features/TextExpander/TextExpanderSettingsView.swift` - New SwiftUI settings page (toggle, list, CRUD, filters).
- `macos/Features/TextExpander/TextExpanderSnippetEditorView.swift` - Snippet add/edit UI and validation surface.
- `macos/Features/Permissions/PermissionsPlaceholderView.swift` - Add/extend Input Monitoring guidance.
- `macos/Core/Services/NativePermissionService.swift` - Input Monitoring status/request/recovery integration.
- `tests/unit/TextExpansionEngineTests.swift` - Unit tests for trigger matching, boundaries, and filter behavior.
- `tests/unit/TextExpanderStoreTests.swift` - Unit tests for snippet persistence and migration behavior.
- `tests/unit/TextExpanderRuntimeTests.swift` - Unit tests for AppContainer orchestration and undo/recovery paths.
- `tests/integration/TextExpanderIntegrationTests.swift` - Integration tests for end-to-end expansion and fallback behavior.
- `docs/protocol.md` - Update only if new command/event contracts are added.
- `docs/features.md` - Add text expander scope and release placement.
- `docs/architecture.md` - Document text expander services and runtime flow.

### Notes

- This task file is generated from `tasks/prd-text-expander.md`.
- Scope target: Text Expander v1 (local-first, macOS native, no cloud sync).
- Reuse existing insertion/fallback/recovery patterns already in Flow.
- Global monitoring must stay lightweight: capped rolling buffer, no per-key disk writes, no raw keystroke persistence.

## Instructions for Completing Tasks

IMPORTANT: As each task or sub-task is completed, update this file by changing `- [ ]` to `- [x]`.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a new branch for this feature (`git checkout -b feature/text-expander`)

- [x] 1.0 Define text expander domain model and persistence
  - [x] 1.1 Add `TextExpanderModels` with snippet schema (`id`, `trigger`, `replacement`, `enabled`, app filters, timestamps).
  - [x] 1.2 Extend `AppConfig` for text expander settings (master toggle and defaults).
  - [x] 1.3 Implement `TextExpanderStore` with local JSON load/save and backward-compatible decode defaults.
  - [x] 1.4 Wire `AppContainer` state + public APIs for snippet CRUD and setting updates.

- [x] 2.0 Implement global input monitoring and trigger matching pipeline
  - [x] 2.1 Add input monitoring protocol/service abstraction in `ServiceProtocols`.
  - [x] 2.2 Implement native monitor service to capture key-down events and focused app bundle id.
  - [x] 2.3 Add minimal rolling input buffer (target max 128 chars) and reset rules on focus/session changes.
  - [x] 2.4 Implement `TextExpansionEngine` for trigger matching with boundary validation (`space`, `enter`, `tab`, punctuation).
  - [x] 2.5 Add app allow/deny filter checks before expansion execution.
  - [x] 2.6 Add runtime metrics counters for monitor events, match hits, skipped matches, and trigger-to-expansion latency.

- [x] 3.0 Implement expansion execution, fallback, and undo integration
  - [x] 3.1 Add recursion guard so synthetic expansion keystrokes do not retrigger the matcher.
  - [x] 3.2 Implement trigger removal + replacement insertion using existing accessibility-first insertion path.
  - [x] 3.3 Integrate fallback insertion/copy behavior for expansion failures with recoverable status messaging.
  - [x] 3.4 Reuse post-insert undo window for the last expansion result.
  - [x] 3.5 Pause/suppress expansion pipeline while hold-to-talk dictation is active.

- [x] 4.0 Build Text Expander settings UI (toggle, snippet CRUD, app filters)
  - [x] 4.1 Add a `Text Expander` tab in `SettingsRootView`.
  - [x] 4.2 Create settings page with master toggle, enable/disable per snippet, and persistence status pill.
  - [x] 4.3 Add snippet list UI with create/edit/delete actions.
  - [x] 4.4 Add snippet editor view with trigger uniqueness validation and replacement preview.
  - [x] 4.5 Add app filter editor (allow all, selected apps include/exclude behavior) with clear explanatory copy.

- [x] 5.0 Extend permissions/onboarding and diagnostics for expander runtime
  - [x] 5.1 Extend `PermissionKind` and native permission service for Input Monitoring state/recovery handling.
  - [x] 5.2 Update permissions onboarding UI and request/recovery actions to include Input Monitoring.
  - [x] 5.3 Add diagnostics entries for expansion success/failure and skip reasons (disabled, app filtered, boundary mismatch).
  - [x] 5.4 Add privacy guardrails ensuring no raw typed history is persisted (only aggregate counters and safe metadata).

- [ ] 6.0 Add unit/integration test coverage and finalize docs updates
  - [x] 6.1 Add unit tests for matcher logic (exact trigger, boundary chars, overlap, disabled snippets).
  - [x] 6.2 Add unit tests for app filtering behavior and recursion-guard behavior.
  - [x] 6.3 Add unit tests for `TextExpanderStore` persistence and backward-compatible decoding.
  - [x] 6.4 Add integration test for end-to-end expansion in active app context with successful insertion.
  - [x] 6.5 Add integration test for insertion failure path with fallback recovery and undo coverage.
  - [x] 6.6 Add performance check for monitor/matcher overhead (simulate burst typing, confirm budget alignment).
  - [x] 6.7 Update `docs/features.md`, `docs/architecture.md`, and `docs/protocol.md` (if contract changed).
  - [ ] 6.8 Run `swift test` and complete manual smoke checks before merge.
