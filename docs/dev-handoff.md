# Developer Handoff Context

## 1. Current Runtime Baseline
- Platform: macOS 14+, Apple Silicon baseline.
- Speech path: native `SFSpeechRecognizer` + `AVAudioEngine`.
- Stable global hold-to-talk trigger on `main`: `cmd+shift+space` (Carbon hotkey).
- Accessibility-first insertion is primary; fallback insert/copy is enabled.

## 2. Build and Test Commands (Preferred)
Use deterministic module cache paths to avoid environment-specific failures:

```bash
mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && \
SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache \
CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache \
swift build
```

```bash
mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && \
SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache \
CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache \
swift test
```

For permission-accurate local app runs:

```bash
./scripts/run-dev-app-bundle.sh
```

## 3. Process Management Commands
Find running Flow processes:

```bash
ps -A -o pid,ppid,command | rg -i "(/Flow\\.app/Contents/MacOS/Flow|\\.build/Flow\\.app/Contents/MacOS/Flow)"
```

Terminate all running Flow processes:

```bash
ps -A -o pid,ppid,command | rg -i "(/Flow\\.app/Contents/MacOS/Flow|\\.build/Flow\\.app/Contents/MacOS/Flow)" | awk '{print $1}' | xargs -r kill -TERM
```

## 4. Manual Smoke Checklist
1. Launch Flow and confirm menu bar icon opens popover.
2. Open Settings from popover (`SettingsLink`) and verify tabs render.
3. Hold-to-talk in TextEdit and Terminal; confirm final word is preserved.
4. Confirm insertion fallback path and post-insert undo behavior.
5. Confirm no duplicate Flow processes remain after restart.

## 5. Notes for Next Agent
- If menu bar popover is not clickable, first verify only one Flow process is running.
- If permission prompts are missing, run via bundled app and reset TCC for `com.flowapp.dev`.
