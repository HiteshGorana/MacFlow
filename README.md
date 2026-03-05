# MacFlow

MacFlow is a macOS-native voice-to-text app built with Swift + SwiftUI on top of Apple Speech (`SFSpeechRecognizer` + `AVAudioEngine`).

[![Release](https://img.shields.io/github/v/release/HiteshGorana/MacFlow)](https://github.com/HiteshGorana/MacFlow/releases)
[![Stars](https://img.shields.io/github/stars/HiteshGorana/MacFlow?style=social)](https://github.com/HiteshGorana/MacFlow/stargazers)

<p align="center">
  <img src="assets/icons/AppIcon-1024.png" alt="MacFlow app icon" width="180" />
</p>

## Why MacFlow

- Fast hold-to-talk dictation for everyday writing.
- Local-first pipeline with on-device recognition preference.
- Reliable insertion with Accessibility-first + fallback copy/insert.
- Built for macOS only (no Electron, no cloud ASR dependency).

## Core Features

- Hold-to-talk dictation with real-time partial transcript.
- Final transcript commit on trigger release.
- Voice waveform capsule and menu bar runtime feedback.
- Text Expander snippets (`:trigger` -> expansion).
- Spoken Snippets (spoken phrase -> expanded final text).
- Post-insert undo window and recovery shortcuts.
- Permission onboarding/recovery (Microphone, Speech, Accessibility, Input Monitoring).
- Performance profiles + local diagnostics + privacy retention controls.

## Quick Start (Dev)

```bash
git clone git@github.com:HiteshGorana/MacFlow.git
cd MacFlow
./scripts/run-dev-app-bundle.sh
```

Optional release launch:

```bash
./scripts/run-dev-app-bundle.sh release
```

## Install to Applications

```bash
./scripts/run-dev-app-bundle.sh release
ditto .build/MacFlow.app /Applications/MacFlow.app
open -a MacFlow
```

## Create Drag-and-Drop DMG Installer

```bash
./scripts/create-installer-dmg.sh release
```

Output:
- `dist/MacFlow-Installer-release.dmg`

Open the DMG and drag `MacFlow.app` into `Applications`.

## Releases

- Download builds from: <https://github.com/HiteshGorana/MacFlow/releases>
- Pushing a tag like `v0.1.0` triggers GitHub Actions to publish a release with DMG.

Create a new release tag:

```bash
git tag v0.1.0
git push origin v0.1.0
```

## Permissions

Grant these on first run:

- Microphone
- Speech Recognition
- Accessibility
- Input Monitoring (for Text Expander)

If permission state gets stuck:

```bash
tccutil reset Microphone com.flowapp.dev
tccutil reset SpeechRecognition com.flowapp.dev
tccutil reset Accessibility com.flowapp.dev
```

## Default Trigger

- `cmd + shift + space` for hold-to-talk.

## Verify Build

```bash
mkdir -p /tmp/swift-module-cache /tmp/swiftpm-cache && SWIFTPM_MODULECACHE_OVERRIDE=/tmp/swift-module-cache CLANG_MODULE_CACHE_PATH=/tmp/swift-module-cache swift test
```

## Documentation

- [AGENTS.md](AGENTS.md)
- [Architecture](docs/architecture.md)
- [Features](docs/features.md)
- [UI/UX](docs/ui-ux.md)
- [User Flow](docs/user-flow.md)
- [Protocol](docs/protocol.md)

## Help MacFlow Trend on GitHub

If you want this repo to trend, these actions matter most:

1. Star the repo and ask your team to star it.
2. Share short product clips/screenshots on X/LinkedIn with repo link.
3. Open high-quality issues and discussions (active repos rank better).
4. Publish small, frequent releases with clear release notes.
5. Add strong GitHub topics (`macos`, `swiftui`, `speech-to-text`, `dictation`, `productivity`).
