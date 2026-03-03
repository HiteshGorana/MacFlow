## Relevant Files

- `Package.swift` - Swift package/workspace bootstrap configuration.
- `Flow.xcodeproj/project.pbxproj` - Xcode project baseline (if this project format is used).
- `macos/App/FlowApp.swift` - App entry point and lifecycle bootstrap.
- `macos/Features/` - Feature module placeholders and boundaries.
- `macos/Core/` - Baseline service protocols/stubs (speech, insertion, permissions, config, diagnostics).
- `macos/UI/` - Shared SwiftUI design-system primitives.
- `tests/unit/` - Unit test target bootstrap and initial tests.
- `tests/integration/` - Integration smoke tests for startup/service wiring.
- `.github/workflows/ci.yml` - CI workflow for `swift build` + `swift test`.
- `docs/README.md` - Developer-facing docs index and setup references.

### Notes

- This task file is generated from `tasks/prd-project-setup.md`.
- Complete this setup before starting most feature implementation files.
- Keep folder/module naming consistent with `docs/architecture.md`.

## Instructions for Completing Tasks

IMPORTANT: As you complete each task, check it off by changing `- [ ]` to `- [x]`.  
Update this file after each sub-task completion.

## Tasks

- [ ] 0.0 Create feature branch
  - [ ] 0.1 Create and checkout a branch (for example: `git checkout -b feature/project-setup`)

- [ ] 1.0 Finalize setup conventions from existing docs
  - [ ] 1.1 Confirm module boundaries against `docs/architecture.md`.
  - [ ] 1.2 Confirm coding/testing guardrails from `AGENTS.md`.
  - [ ] 1.3 Confirm protocol ownership and versioning rules from `docs/protocol.md`.

- [ ] 2.0 Bootstrap repository structure and baseline app shell
  - [ ] 2.1 Create initial directory structure for `macos/App`, `macos/Features`, `macos/Core`, `macos/UI`, `tests/unit`, and `tests/integration`.
  - [ ] 2.2 Add minimal app entry point and startup flow (`FlowApp.swift`) with placeholder surfaces.
  - [ ] 2.3 Add baseline service interfaces/stubs for speech, insertion, permissions, diagnostics, and config.

- [ ] 3.0 Configure build and test tooling
  - [ ] 3.1 Add/update package/project configuration so `swift build` succeeds.
  - [ ] 3.2 Add test target scaffolding and at least one unit + one integration-smoke test.
  - [ ] 3.3 Validate `swift test` passes locally with bootstrap targets.

- [ ] 4.0 Add CI and contributor setup guidance
  - [ ] 4.1 Create/update CI workflow to run `swift build` and `swift test`.
  - [ ] 4.2 Add quick-start setup steps in docs for new contributors.
  - [ ] 4.3 Verify docs index references setup-related files and commands.

- [ ] 5.0 Validate readiness for feature implementation
  - [ ] 5.1 Confirm baseline app boots on target environment (`macOS 14+`, Apple Silicon baseline).
  - [ ] 5.2 Confirm no unresolved project-structure ambiguity remains for feature owners.
  - [ ] 5.3 Mark completed tasks and record any follow-up setup debt explicitly.
