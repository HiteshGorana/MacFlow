import FlowCore

func runNativeInsertionRoutingUnitChecks() {
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.apple.Terminal"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.googlecode.iTerm2"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "dev.warp.Warp-Stable"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "io.alacritty"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.github.wez.wezterm"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "net.kovidgoyal.kitty"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "dev.zed.Zed"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.google.antigravity"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.apple.terminal"))
    assert(NativeInsertionService.prefersPasteInsertion(for: "com.apple.TextEdit"))
    assert(!NativeInsertionService.prefersPasteInsertion(for: "com.flowapp.dev"))
    assert(!NativeInsertionService.prefersPasteInsertion(for: "com.example.unknown.app"))
    assert(!NativeInsertionService.prefersPasteInsertion(for: nil))
}

private let _nativeInsertionRoutingUnitChecksExecuted: Void = {
    runNativeInsertionRoutingUnitChecks()
}()
