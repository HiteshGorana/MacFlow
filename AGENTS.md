# Repository Guidelines

## Project Structure & Module Organization
- `macos/App/`: app entry point and lifecycle (`FlowApp.swift`).
- `macos/Features/`: feature modules (`Dictation`, `Permissions`, `Insertion`, `Settings`).
- `macos/UI/`: reusable SwiftUI design-system components.
- `macos/Core/`: speech services, audio pipeline, insertion logic.
- `macos/Core/Speech/`: native recognition pipeline (`SFSpeechRecognizer` + `AVAudioEngine`).
- `tests/unit/`: Swift unit tests.
- `tests/integration/`: speech, permission, and insertion integration tests.
- `assets/`: icons, localization strings, fixtures.
- `docs/`: architecture, feature, UX, flow, and protocol specs.

## Platform & Architecture Guardrails
- Platform scope: macOS only (`macOS 14+`, Apple Silicon baseline).
- Language stack: Swift + SwiftUI. Do not add Electron or cross-platform UI layers.
- Speech runtime: Apple Speech only (`SFSpeechRecognizer` + `AVAudioEngine`); do not add Whisper/bundled ASR engines.
- UX default: hold-to-talk with Accessibility-first insertion and fallback behavior.
- Internal command/event contracts must follow [docs/protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md).
- On-device recognition is default. Any non-local path must be explicit and opt-in.

## Performance & Reliability Targets
- Transcript latency: p50 first partial `<300ms`, p95 `<500ms`.
- Idle overhead: CPU `<2%` when dictation is inactive.
- Active session budget: CPU `<35%`, memory `<600MB`.

## Build, Test, and Development Commands
- `swift package resolve`: fetch package dependencies.
- `swift build`: compile the app modules.
- `swift test`: run all Swift tests.
- `xcodebuild -scheme Flow -destination 'platform=macOS' build`: CI-style macOS build (when `Flow.xcodeproj` exists).

### Stable Local Command Context (Agent Handoff)
- Prefer deterministic cache paths in this repo when running Swift commands:
  - `mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache swift build`
  - `mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache swift test`
- For permission-accurate local runs, use:
  - `./scripts/run-dev-app-bundle.sh`
- Process sanity commands used during debugging:
  - `ps -A -o pid,ppid,command | rg -i "(/Flow\\.app/Contents/MacOS/Flow|\\.build/Flow\\.app/Contents/MacOS/Flow)"`
  - `... | awk '{print $1}' | xargs -r kill -TERM`

## Coding Style & Naming Conventions
- Indentation: 4 spaces.
- Types and SwiftUI views: `PascalCase`.
- Functions, properties, and variables: `camelCase`.
- Keep UI declarative; keep speech/audio logic in `Core`.

## Testing Guidelines
- Unit test files end with `Tests.swift` and mirror source module names.
- Add integration tests for microphone permission flow, streaming partial/final transcripts, and insertion fallback paths.
- Target at least 80% coverage on `Core` speech/insertion modules.
- Any protocol change must update [protocol.md](/Users/hiteshgorana/Documents/side-projects/flow/docs/protocol.md) and related tests.

## Commit & Pull Request Guidelines
- Use Conventional Commits: `feat(dictation): ...`, `fix(ui): ...`, `chore(build): ...`.
- PRs must include: concise summary, linked issue (if any), and `swift test` output.
- UI changes require screenshots or short recordings.

## Security & Configuration Tips
- Never commit secrets, raw user audio, or local diagnostic dumps.
- Keep machine-specific values in `.env.local` (gitignored).
- Prefer on-device recognition and request only required macOS permissions.
- Retention: recent transcript snippets keep max 3 items and auto-expire after 24 hours.
- Diagnostics logs are local-only and rotate with a 7-day retention default.

## Current Runtime Context
- Default global hold-to-talk trigger in `main`: `cmd+shift+space` via Carbon `RegisterEventHotKey` in `macos/App/GlobalHotkeyMonitor.swift`.
- `fn`-hold triggering should be treated as experimental and must include manual menu-bar clickability regression checks before merge.

## Testing & Verification Workflow
- Automated:
  - Run `swift test` (using cache override command above) after every behavior change.
- Manual smoke (minimum before merge):
  - Launch dev bundle: `./scripts/run-dev-app-bundle.sh`
  - Verify menu bar icon opens popover and `Open Settings` works.
  - Verify hold-to-talk start/stop and final insertion in TextEdit + Terminal.
  - Verify fallback insertion and post-insert undo paths.
