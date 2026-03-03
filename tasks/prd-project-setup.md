# PRD: Project Setup and Bootstrap

## 1. Introduction/Overview
Establish a production-ready macOS-native project foundation for Flow before feature implementation begins.  
This setup removes ambiguity for contributors and ensures all feature work starts from a consistent baseline.

## 2. Goals
- Create a reliable Swift + SwiftUI project scaffold aligned with `docs/architecture.md`.
- Standardize local development, testing, and CI commands.
- Define repository conventions for modules, tests, and docs.
- Ensure the baseline app builds and tests pass on `macOS 14+` (Apple Silicon baseline).

## 3. User Stories
- As a contributor, I want a ready-to-run project structure so I can start building features immediately.
- As a maintainer, I want consistent tooling and checks so merges remain stable.
- As a new developer, I want clear setup instructions so I can run the app and tests without guesswork.

## 4. Functional Requirements
1. The repository must include initial macOS app/module folders matching architecture docs (`macos/App`, `macos/Features`, `macos/Core`, `macos/UI`, `tests/unit`, `tests/integration`).
2. The repository must include baseline build/test configuration for Swift tooling and an Xcode-compatible project setup.
3. The repository must include a minimal runnable app shell (menu bar entry + basic settings entry point) to validate startup.
4. The repository must include baseline service interfaces/stubs for speech, insertion, permissions, diagnostics, and config.
5. The repository must include CI checks for `swift build` and `swift test`.
6. The repository must include contributor-facing setup instructions and command references.
7. The repository must include baseline test targets with at least one passing unit test and one passing integration-smoke test.

## 5. Non-Goals (Out of Scope)
- Implementing full dictation features from `docs/features.md`.
- UI polishing beyond basic bootstrap surfaces.
- Performance optimization beyond confirming build/test stability.
- Adding cross-platform/Electron support.

## 6. Design Considerations (Optional)
- Keep the bootstrap UI minimal and native, matching `docs/ui-ux.md` direction.
- Use clear placeholder states for unfinished features to reduce confusion.

## 7. Technical Considerations (Optional)
- Follow protocol ownership and schema rules in `docs/protocol.md`.
- Keep privacy defaults aligned with `AGENTS.md` (local-only diagnostics, no raw audio storage by default).
- Ensure folder/module names match docs to avoid drift.

## 8. Success Metrics
- A new developer can clone, build, and run the baseline app in under 15 minutes.
- `swift build` and `swift test` pass locally and in CI.
- Bootstrap structure is in place and referenced by existing task files.
- No unresolved ambiguity remains for where new feature code should live.

## 9. Open Questions
- Should we use pure Swift Package + Xcode workspace, or a single Xcode project as the source of truth?
- Do we want optional pre-commit hooks in v1 setup, or keep setup minimal?
- Should CI run on every push only, or also on pull request drafts?
