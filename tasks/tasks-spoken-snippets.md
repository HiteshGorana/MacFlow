## Relevant Files

- `macos/Core/Models/SpokenSnippetModels.swift` - Domain models for spoken snippet records and runtime matching metadata.
- `macos/Core/Models/AppConfig.swift` - Persist spoken snippets feature toggle/defaults.
- `macos/Core/AppContainer.swift` - Orchestrates final transcript expansion, runtime state, diagnostics, and insertion handoff.
- `macos/Core/Protocols/ServiceProtocols.swift` - Optional protocol updates if expansion service abstraction is introduced.
- `macos/Core/Services/SpokenSnippetExpansionEngine.swift` - Trigger normalization, boundary-aware matching, longest-trigger selection, replacement logic.
- `macos/Core/Services/TextExpanderStore.swift` - Optional reuse/extension for snippet persistence if shared storage is selected.
- `macos/Core/Services/FileConfigStore.swift` - Config persistence updates for spoken snippet settings.
- `macos/Features/TextExpander/TextExpanderSettingsView.swift` - Add spoken snippets section (toggle + CRUD).
- `macos/Features/TextExpander/TextExpanderSnippetEditorView.swift` - Extend editor for spoken trigger phrase and content validation.
- `tests/unit/SpokenSnippetExpansionEngineTests.swift` - Unit coverage for matching, overlap, boundary behavior, and replacement correctness.
- `tests/unit/SpokenSnippetRuntimeTests.swift` - Unit tests for AppContainer integration and failure/recovery state handling.
- `tests/integration/SpokenSnippetsIntegrationTests.swift` - End-to-end expansion checks through dictation commit and insertion pathways.
- `docs/features.md` - Document spoken snippets scope and rollout phase.
- `docs/architecture.md` - Add spoken snippet expansion stage in final transcript pipeline.
- `docs/protocol.md` - Update only if new command/event contracts are added.

### Notes

- This task list is generated from `tasks/prd-spoken-snippets.md`.
- Scope target: Spoken Snippets v1 for final transcript commit path.
- Keep implementation local-first and macOS-native; no Electron or cloud dependencies.
- Reuse existing insertion and fallback paths to avoid introducing a parallel text insertion stack.

## Instructions for Completing Tasks

IMPORTANT: As each task or sub-task is completed, update this file by changing `- [ ]` to `- [x]`.

## Tasks

- [x] 0.0 Create feature branch
  - [x] 0.1 Create and checkout a branch for this feature (for example: `git checkout -b feature/spoken-snippets`)

- [x] 1.0 Define spoken snippet domain model and persistence
  - [x] 1.1 Add spoken snippet models (`id`, `triggerPhrase`, `expandedText`, `enabled`, timestamps).
  - [x] 1.2 Extend app config with spoken snippets master toggle and defaults.
  - [x] 1.3 Implement or extend local persistence for spoken snippets with backward-compatible decode behavior.
  - [x] 1.4 Add AppContainer state + CRUD APIs for spoken snippet management.

- [x] 2.0 Build spoken snippet expansion engine
  - [x] 2.1 Implement phrase normalization (case-insensitive, whitespace-collapsed).
  - [x] 2.2 Implement boundary-aware matching and replacement for natural sentence text.
  - [x] 2.3 Implement overlap handling with longest-trigger-wins behavior.
  - [x] 2.4 Add recursion guard to prevent expanded content from re-triggering new expansions in the same pass.
  - [x] 2.5 Add expansion diagnostics payload (matched trigger IDs/count, elapsed ms).

- [x] 3.0 Integrate expansion in final transcript commit pipeline
  - [x] 3.1 Insert expansion stage in `handleFinalTranscript(...)` before accessibility insertion.
  - [x] 3.2 Ensure expansion respects feature toggle and snippet enablement flags.
  - [x] 3.3 Ensure fallback insertion/copy paths still receive expanded text on insertion failure.
  - [x] 3.4 Verify no behavior regression for sessions with no snippet matches.
  - [x] 3.5 Add status messaging for expansion-applied and expansion-skipped paths where appropriate.

- [x] 4.0 Add Spoken Snippets settings UI
  - [x] 4.1 Add master toggle for spoken snippets in settings.
  - [x] 4.2 Add snippet list UI with add/edit/delete/enable-disable actions.
  - [x] 4.3 Add validation rules (non-empty trigger/content, duplicate trigger prevention).
  - [x] 4.4 Add preview surface to test input transcript and resulting expanded output.
  - [x] 4.5 Keep accessibility labels and keyboard navigation consistent with existing settings views.

- [ ] 5.0 Add test coverage and finalize docs
  - [x] 5.1 Add unit tests for matching behavior (exact, case variation, punctuation boundaries, overlaps).
  - [x] 5.2 Add unit tests for runtime integration (toggle off/on, disabled snippet, insertion failure fallback).
  - [x] 5.3 Add integration test for hold-to-talk -> final transcript -> spoken snippet expansion -> insertion.
  - [x] 5.4 Add integration test for no-match and duplicate-trigger edge cases.
  - [x] 5.5 Update `docs/features.md` and `docs/architecture.md` with spoken snippets behavior and placement.
  - [ ] 5.6 Run `swift test` and complete manual smoke checks (TextEdit, Terminal, Zed).

Notes:
- `swift test` completed successfully.
- Manual smoke checks in TextEdit/Terminal/Zed are pending local GUI verification.
