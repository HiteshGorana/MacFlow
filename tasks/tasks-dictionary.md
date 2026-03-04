## Relevant Files

- `macos/Core/Models/DictionaryModels.swift` - Dictionary domain schema (`entryType`, `scope`, normalization metadata).
- `macos/Core/Models/AppConfig.swift` - Persist dictionary feature toggle/defaults.
- `macos/Core/Models/ProtocolModels.swift` - Optional config patch support if protocol fields are added.
- `macos/Core/Protocols/ServiceProtocols.swift` - Dictionary store/service protocol abstractions.
- `macos/Core/Services/DictionaryStore.swift` - Local JSON persistence for personal/shared dictionaries.
- `macos/Core/Services/DictionaryNormalizationEngine.swift` - Matching, overlap, precedence, replacement logic.
- `macos/Core/AppContainer.swift` - Runtime state, CRUD APIs, normalization stage, diagnostics.
- `macos/App/FlowApp.swift` - Dependency wiring for file-backed dictionary stores/services.
- `macos/Features/Settings/SettingsRootView.swift` - Add Dictionary tab/page entry.
- `macos/Features/Dictionary/DictionarySettingsView.swift` - Dictionary UI (toggle, list, preview, import/export).
- `macos/Features/Dictionary/DictionaryEntryEditorView.swift` - Entry editor and validation rules.
- `tests/unit/DictionaryNormalizationEngineTests.swift` - Unit coverage for matching/precedence/overlap behavior.
- `tests/unit/DictionaryRuntimeTests.swift` - Unit tests for AppContainer integration and fallback compatibility.
- `tests/integration/DictionaryIntegrationTests.swift` - End-to-end final transcript -> dictionary normalize -> insertion path.
- `docs/features.md` - Add Dictionary feature scope.
- `docs/architecture.md` - Add Dictionary pipeline placement and services.
- `docs/protocol.md` - Update if command/event/config contract changes.

### Notes

- This task file is generated from `tasks/prd-dictionary.md`.
- Scope target: Dictionary v1 (local-first personal + shared pack support).
- Keep implementation macOS-native (Swift/SwiftUI) and local-only.
- Reuse existing insertion, fallback, and diagnostics pathways.

## Instructions for Completing Tasks

IMPORTANT: As each task or sub-task is completed, update this file by changing `- [ ]` to `- [x]`.

## Tasks

- [ ] 0.0 Create feature branch
  - [ ] 0.1 Create and checkout a branch for this feature (example: `git checkout -b feature/dictionary`)

- [ ] 1.0 Define dictionary domain model and persistence
  - [ ] 1.1 Add dictionary models (`id`, `trigger`, `output`, `entryType`, `scope`, `enabled`, timestamps).
  - [ ] 1.2 Extend app config with dictionary master toggle and decode defaults.
  - [ ] 1.3 Implement local JSON stores for personal and shared dictionaries.
  - [ ] 1.4 Add AppContainer state + CRUD APIs for dictionary entry management.

- [ ] 2.0 Build dictionary normalization engine
  - [ ] 2.1 Implement normalization (case-insensitive, whitespace-collapsed).
  - [ ] 2.2 Implement boundary-aware phrase matching.
  - [ ] 2.3 Implement overlap resolution with longest-trigger-wins behavior.
  - [ ] 2.4 Add precedence rules (`personal` entries override conflicting `shared` entries).
  - [ ] 2.5 Implement one-pass replacement to prevent recursive re-triggering.
  - [ ] 2.6 Add diagnostics payload for match counts, entry ids, and elapsed ms.

- [ ] 3.0 Integrate dictionary normalization in transcript pipeline
  - [ ] 3.1 Add normalization stage in `handleFinalTranscript(...)` before spoken snippets and insertion.
  - [ ] 3.2 Ensure stage respects dictionary master toggle and entry enable flags.
  - [ ] 3.3 Ensure fallback insertion/copy receives normalized text on accessibility failure.
  - [ ] 3.4 Verify no regression when no dictionary matches occur.
  - [ ] 3.5 Add status messaging for applied/skipped dictionary paths.

- [ ] 4.0 Add Dictionary settings UI (Personal + Shared)
  - [ ] 4.1 Add Dictionary tab/page entry in settings navigation.
  - [ ] 4.2 Add master toggle and runtime status surface.
  - [ ] 4.3 Add entry list UI with add/edit/delete/enable-disable actions.
  - [ ] 4.4 Add entry validation (non-empty trigger/output, duplicate prevention within effective scope).
  - [ ] 4.5 Add preview surface (`input transcript` -> `normalized output`).
  - [ ] 4.6 Add shared pack import/export controls and error messaging.
  - [ ] 4.7 Keep accessibility labels and keyboard navigation consistent with existing settings views.

- [ ] 5.0 Add test coverage and update documentation
  - [ ] 5.1 Add unit tests for exact match, case variation, punctuation boundaries, and overlaps.
  - [ ] 5.2 Add unit tests for personal vs shared precedence and duplicate conflict handling.
  - [ ] 5.3 Add unit tests for one-pass recursion guard behavior.
  - [ ] 5.4 Add integration test for hold-to-talk -> final transcript -> dictionary normalization -> insertion.
  - [ ] 5.5 Add integration test for no-match and fallback insertion compatibility.
  - [ ] 5.6 Update `docs/features.md`, `docs/architecture.md`, and `docs/protocol.md` as needed.
  - [ ] 5.7 Run `swift test` and complete manual smoke checks (TextEdit, Terminal, Zed).
