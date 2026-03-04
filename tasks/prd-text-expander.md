# PRD: Text Expander

## 1. Introduction/Overview
Add a macOS-native Text Expander feature to Flow that works like Espanso for core expansion workflows.

Users type short triggers (example: `:sig`) and Flow expands them into full text in the active app. The feature must stay local-first, fast, and reliable across common input surfaces while preserving existing dictation behavior.

## 2. Goals
- Ship a v1 text-expansion workflow for static snippets and app-aware rules.
- Keep expansion latency low enough to feel instant (target p95 under 50ms from trigger boundary to inserted expansion).
- Prevent data loss with robust fallback and undo behavior.
- Keep privacy posture local-only (no remote snippet sync in v1).

## 3. User Stories
- As a user, I want to type short triggers and get full phrases instantly so repetitive writing is faster.
- As a user, I want to limit snippets to certain apps so expansions happen only where expected.
- As a user, I want to disable text expansion quickly when needed.
- As a user, I want to undo an expansion when the trigger fires unintentionally.

## 4. Functional Requirements
1. The system must allow users to create, edit, delete, and enable/disable snippets in Settings.
2. A snippet must include at minimum: `id`, `trigger`, `replacement`, `enabled`, and optional app filter list.
3. The system must monitor user typing globally and maintain only a minimal in-memory rolling buffer for matching.
4. The system must support trigger expansion on boundary keys (`space`, `enter`, `tab`, punctuation).
5. The system must validate app filters before expansion and skip expansion when the frontmost app is not allowed.
6. On expansion, the system must remove typed trigger text and insert replacement text into the focused input.
7. Expansion must use existing insertion strategy order (accessibility-first, fallback path when needed).
8. The system must provide a recoverable failure state if expansion insertion fails (copy fallback + retry action).
9. The system must provide a user-visible toggle to enable/disable the entire Text Expander feature.
10. The system must provide a short undo window for the last expansion event.
11. The system must persist snippet definitions and feature settings across restarts.
12. The system must add diagnostics entries for expansion success/failure and include unit/integration coverage.

## 5. Non-Goals (Out of Scope)
- Cross-device snippet sync.
- Shell/script execution variables and command injection features.
- Full Espanso package ecosystem compatibility in v1.
- Non-macOS platform support.

## 6. Design Considerations
- Add a dedicated `Text Expander` Settings tab with:
  - master toggle
  - snippet list and editor
  - app filter controls
  - expansion diagnostics summary
- Reuse existing Flow visual language and status pill patterns.

## 7. Technical Considerations
- Add new models/services under `macos/Core` for snippets, matching, and expansion execution.
- Extend permissions/onboarding for Input Monitoring where required.
- Reuse `NativeInsertionService` and fallback insertion to avoid duplicate text-write pathways.
- Update protocol docs only if new internal commands/events are introduced.

## 8. Success Metrics
- Expansion success rate >99% in supported apps during manual QA.
- Expansion latency p95 <50ms after trigger boundary.
- No measurable regression to dictation idle CPU budget.
- Zero transcript/snippet loss in tested failure/recovery paths.

## 9. Open Questions
- Should v1 support snippet import from Espanso YAML directly, or defer to v1.1?
- Should app filters default to allow-all or explicit allow-list?
- Should expansion use immediate replacement or delayed replacement for terminal-like apps?
