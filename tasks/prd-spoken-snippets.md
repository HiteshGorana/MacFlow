# PRD: Spoken Snippets

## 1. Introduction/Overview
Add a macOS-native Spoken Snippets feature to Flow so users can say short trigger phrases during dictation and automatically insert longer reusable text.

Example: if trigger is `my flow referral` and content is `Hey, use my referral link to get 1 month off Wispr Flow! https://wisprflow.ai/r?HITESH236`, saying `my flow referral` should insert the full saved content.

Goal: reduce repetitive speaking/typing while keeping dictation fast, local-first, and reliable.

## 2. Goals
- Ship v1 spoken snippet expansion for final transcript commit path.
- Keep expansion overhead low (target p95 under 20ms for matching + replacement on a typical transcript).
- Preserve current insertion reliability (Accessibility-first with fallback behavior).
- Keep all snippet processing local-only.

## 3. User Stories
- As a user, I want to define spoken triggers so repeated messages insert instantly.
- As a user, I want spoken snippets to work in any app where Flow can currently insert text.
- As a user, I want to enable/disable spoken snippets quickly if I do not need them.
- As a user, I want predictable expansion behavior without accidental replacements.

## 4. Functional Requirements
1. The system must allow users to create, edit, delete, and enable/disable spoken snippets in Settings.
2. A spoken snippet must include `id`, `triggerPhrase`, `expandedText`, `enabled`, and timestamps.
3. The system must provide a master toggle for spoken snippets.
4. The system must apply spoken snippet expansion in the final transcript pipeline before insertion.
5. Matching must be case-insensitive and whitespace-normalized.
6. Matching must use word boundaries and longest-trigger-wins behavior for overlapping triggers.
7. The system must prevent recursive re-expansion inside expanded text.
8. The system must keep expansion local-only with no cloud sync in v1.
9. The system must record diagnostics for expansion apply/skip/failure paths.
10. The system must include unit and integration tests for happy path, overlap, and failure/recovery paths.

## 5. Non-Goals (Out of Scope)
- Partial transcript expansion while user is still speaking.
- Cloud sync/import marketplace.
- Cross-platform support beyond macOS.
- LLM-based semantic snippet matching in v1.

## 6. Design Considerations
- Add a `Spoken Snippets` section under existing settings with:
  - master toggle
  - snippet list and CRUD editor
  - trigger uniqueness validation
  - input/output preview
- Keep UX consistent with current Text Expander and settings styles.

## 7. Technical Considerations
- Prefer a dedicated `SpokenSnippetExpansionEngine` in `macos/Core/Services/`.
- Integrate in `AppContainer.handleFinalTranscript(...)` before insertion execution.
- Persist snippet definitions via local config/store (JSON-backed).
- Update protocol docs only if new command/event contracts are introduced.

## 8. Success Metrics
- Spoken snippet match+expand success rate >99% in manual QA for supported apps.
- No regression in hold-to-talk transcript insertion reliability.
- No measurable idle CPU regression; active-session overhead stays within current budget.
- Zero transcript loss in failure/recovery scenarios.

## 9. Open Questions
- Should v1 support app-scoped spoken snippets, or global-only?
- Should punctuation-suffixed trigger variants (for example `my flow referral.`) match by default?
- Should there be a per-snippet “whole-utterance only” mode in v1 or defer to v1.1?
