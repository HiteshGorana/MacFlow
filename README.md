# Flow

Flow is a macOS-native voice-to-text app built with Swift + SwiftUI using Apple Speech (`SFSpeechRecognizer` + `AVAudioEngine`).

## Requirements

- macOS 14+
- Apple Silicon Mac (recommended baseline)
- Xcode Command Line Tools (`xcode-select --install`)
- Swift 6 toolchain (from current Xcode)

## Install & Run (Local Dev)

1. Clone and enter the repo:
   ```bash
   git clone <your-repo-url>
   cd flow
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
