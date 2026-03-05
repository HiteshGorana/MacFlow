# MacFlow

MacFlow is a macOS-native voice-to-text app built with Swift + SwiftUI using Apple Speech (`SFSpeechRecognizer` + `AVAudioEngine`).

## Features (Simple)

- Hold-to-talk dictation (press and hold trigger to speak).
- Real-time partial transcript while you are speaking.
- Final transcript commit when you release.
- On-device speech recognition preference (privacy-first).
- Single-session safety guards (no overlapping dictation sessions).
- Accessibility-first text insertion into focused app.
- Fallback insert/copy if direct insert fails.
- Post-insert undo window for quick rollback.
- Permission onboarding and recovery actions.
- Error pipeline with retry/copy/open-settings shortcuts.
- Global menu bar app with quick controls.
- Voice waveform capsule during live dictation.
- Menu bar status feedback and recent snippets.
- Configurable settings with save-state feedback.
- Light/Dark appearance setting (Dark default).
- Input language and performance profile controls.
- Local diagnostics (refresh/export/clear) for debugging.
- Privacy baseline (local-first, no raw audio retention by default).
- Performance baseline checks (latency, CPU, memory health states).
- Quick Entry panel for manual draft/edit/insert.
- Text Expander snippets (`:trigger` -> long text) with app filters.
- Spoken Snippets (spoken phrase -> expanded final text).
- Snippet search, enable/disable, edit/delete, and preview testing.

## Requirements

- macOS 14+
- Apple Silicon Mac (recommended baseline)
- Xcode Command Line Tools (`xcode-select --install`)
- Swift 6 toolchain (from current Xcode)

## Install & Run (Local Dev)

1. Clone and enter the repo:
   ```bash
   git clone git@github.com:HiteshGorana/MacFlow.git
   cd MacFlow
   ```
2. Build and launch the app bundle:
   ```bash
   ./scripts/run-dev-app-bundle.sh
   ```
   Optional release build:
   ```bash
   ./scripts/run-dev-app-bundle.sh release
   ```

The app launches as a menu bar app (`Flow.app`) from `.build/`.

## Install to /Applications

Use this if you want stable launch behavior (including Launch at Login support).

```bash
./scripts/run-dev-app-bundle.sh release
ditto .build/Flow.app /Applications/Flow.app
open -a Flow
```

## Create a Drag-to-Applications Installer (DMG)

Create a styled installer window like a typical macOS app installer:

```bash
./scripts/create-installer-dmg.sh release
```

Output:
- `dist/Flow-Installer-release.dmg`

Open the DMG and drag `Flow.app` into `Applications`.

## First-Run Permissions

Grant these when prompted:

- Microphone
- Speech Recognition
- Accessibility (for insertion)
- Input Monitoring (required for Text Expander)

If permission state gets stuck, reset and relaunch:

```bash
tccutil reset Microphone com.flowapp.dev
tccutil reset SpeechRecognition com.flowapp.dev
tccutil reset Accessibility com.flowapp.dev
```

## Verify Build

```bash
mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache swift test
```
