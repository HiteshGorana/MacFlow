# PRD: Dictionary

## 1. Introduction/Overview
Add a macOS-native Dictionary feature to Flow so users can teach transcription how to handle custom terms, names, acronyms, capitalization, and simple replacements.

Examples:
- Canonical term: `wispr flow` -> `Wispr Flow`
- Canonical term: `hitesh gorana` -> `Hitesh Gorana`
- Replacement: `btw` -> `by the way`

Goal: make dictation output consistently accurate for user-specific vocabulary while staying local-first, low-latency, and reliable.

## 2. Goals
- Ship v1 personal dictionary normalization for final transcript commit path.
- Support per-entry capitalization and exact output shaping.
- Support simple replacement expansions (example: `btw` -> `by the way`).
- Support Personal and Shared dictionary scopes (local shared pack in v1).
- Keep normalization overhead low (target p95 under 20ms per final transcript).

## 3. User Stories
- As a user, I want Flow to spell names and product terms correctly every time.
- As a user, I want acronyms and capitalization preserved exactly as defined.
- As a user, I want short forms to expand automatically during dictation output.
- As a user, I want team-consistent terms via shared dictionary entries.
- As a user, I want to quickly enable/disable dictionary behavior.

## 4. Functional Requirements
1. The system must allow create/edit/delete/enable-disable of dictionary entries in Settings.
2. Each entry must include: `id`, `trigger`, `output`, `entryType`, `scope`, `enabled`, timestamps.
3. `entryType` must support at least `canonical` and `replacement`.
4. `scope` must support `personal` and `shared`.
5. The system must provide a master dictionary toggle.
6. Dictionary normalization must run on final transcript before insertion.
7. Matching must be case-insensitive and whitespace-normalized.
8. Matching must be boundary-aware and use longest-trigger-wins for overlaps.
9. Replacement must be single-pass to avoid recursive re-triggering.
10. Shared entries must be mergeable with personal entries; personal entries must win conflicts.
11. System must provide local import/export of shared dictionary pack JSON.
12. System must emit local diagnostics for applied/skipped/failure paths.
13. System must include unit + integration tests for matching, precedence, and insertion compatibility.

## 5. Non-Goals (Out of Scope)
- Cloud-synced shared dictionary in v1.
- Real-time server collaboration and conflict sync.
- Partial-transcript mutation while user is still speaking.
- Cross-platform support beyond macOS.

## 6. Design Considerations
- Add a `Dictionary` settings surface with:
  - master toggle
  - personal entries list + CRUD
  - shared entries list + import/export
  - preview input/output test box
- Keep style consistent with existing Settings and Text Expander pages.
- Use clear labels to differentiate canonical corrections vs replacements.

## 7. Technical Considerations
- Add `DictionaryNormalizationEngine` under `macos/Core/Services/`.
- Integrate in transcript pipeline: `final transcript -> dictionary normalize -> spoken snippets -> insertion`.
- Persist personal/shared dictionaries in local JSON stores.
- Keep all processing local; no remote calls.
- Update protocol docs only if new command/event contracts are introduced.

## 8. Success Metrics
- Manual QA correction accuracy >99% for configured dictionary terms.
- No regression in insertion reliability across supported apps.
- No measurable idle CPU regression; active-session overhead remains within current budget.
- No transcript loss in failure/recovery paths.

## 9. Open Questions
- Should shared dictionaries be read-only in-app or editable by all users locally?
- Should dictionary also apply to Quick Entry manual insert text in v1?
- Should dictionary normalization be optional per language profile in future versions?
