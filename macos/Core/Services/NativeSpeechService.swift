import AVFoundation
import Foundation
import Speech

public final class NativeSpeechService:
    SpeechService,
    OnDeviceRecognitionConfigurableSpeechService,
    LanguageConfigurableSpeechService,
    DictationStopTailCaptureConfigurableSpeechService,
    RawAudioStoragePolicyReportingSpeechService,
    PartialTranscriptionStreamingService,
    ConfidenceMetadataStreamingService,
    AudioLevelStreamingSpeechService
{
    public var partialTranscriptHandler: ((String, Double) -> Void)?
    public var transcriptConfidenceHandler: ((String, Double, [TranscriptConfidenceSpan]) -> Void)?
    public var inputAudioLevelHandler: ((Double) -> Void)?

    public var supportsOnDeviceRecognition: Bool {
        recognizer?.supportsOnDeviceRecognition ?? false
    }

    public let storesRawAudioByDefault = false
    public let stopTailCaptureDelayMs = 260
    public private(set) var prefersOnDeviceRecognition: Bool = true
    public private(set) var languageCode: String

    private let audioEngine = AVAudioEngine()
    private let stopFinalResultSettleIntervalSeconds = 0.18
    private let inputLevelFloorDb = -55.0
    private let minInputLevelDispatchInterval = 1.0 / 15.0
    private let minInputLevelDeltaForDispatch = 0.03
    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var isStopping = false
    private var smoothedInputLevel = 0.0
    private var lastInputLevelDispatchedAtUptime = 0.0
    private var lastDispatchedInputLevel = -1.0

    public init(localeIdentifier: String = Locale.current.identifier) {
        self.languageCode = localeIdentifier
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier))
    }

    public func setPrefersOnDeviceRecognition(_ isPreferred: Bool) {
        prefersOnDeviceRecognition = isPreferred
    }

    public func setLanguageCode(_ languageCode: String) {
        let normalized = languageCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return }
        self.languageCode = normalized
        if recognitionTask == nil {
            recognizer = SFSpeechRecognizer(locale: Locale(identifier: normalized))
        }
    }

    public func startDictation() throws {
        guard recognitionTask == nil else { throw FlowBootstrapError.alreadyListening }

        if recognizer == nil {
            recognizer = SFSpeechRecognizer(locale: Locale(identifier: languageCode))
        }

        guard let recognizer, recognizer.isAvailable else {
            throw FlowBootstrapError.startUnavailable
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        let supportsOnDevice = recognizer.supportsOnDeviceRecognition
        request.requiresOnDeviceRecognition = prefersOnDeviceRecognition && supportsOnDevice
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        smoothedInputLevel = 0
        lastInputLevelDispatchedAtUptime = 0
        lastDispatchedInputLevel = -1
        isStopping = false
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            guard let self else { return }
            self.recognitionRequest?.append(buffer)
            self.emitInputAudioLevel(from: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }

            if let result {
                let text = result.bestTranscription.formattedString
                guard !text.isEmpty else { return }
                let stability = result.isFinal ? 1.0 : 0.84
                let spans = result.bestTranscription.segments.map { segment in
                    TranscriptConfidenceSpan(
                        location: segment.substringRange.location,
                        length: segment.substringRange.length,
                        confidence: Double(segment.confidence)
                    )
                }
                if let confidenceHandler = self.transcriptConfidenceHandler {
                    confidenceHandler(text, stability, spans)
                } else {
                    self.partialTranscriptHandler?(text, stability)
                }
            }

            if error != nil {
                if !self.isStopping {
                    self.stopDictation()
                }
            }
        }
    }

    public func stopDictation() {
        guard !isStopping else { return }
        isStopping = true

        let task = recognitionTask
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        task?.finish()
        waitForTrailingRecognitionResult()
        task?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        isStopping = false
        smoothedInputLevel = 0
        lastInputLevelDispatchedAtUptime = 0
        lastDispatchedInputLevel = -1
        dispatchInputAudioLevelToMain(0)
    }

    private func waitForTrailingRecognitionResult() {
        let stopAt = Date().addingTimeInterval(stopFinalResultSettleIntervalSeconds)
        while Date() < stopAt {
            if Thread.isMainThread {
                _ = RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.01))
            } else {
                Thread.sleep(forTimeInterval: 0.01)
            }
        }
    }

    private func emitInputAudioLevel(from buffer: AVAudioPCMBuffer) {
        let rawRms = rmsLevel(from: buffer)
        let normalized = normalizeAudioLevel(rawRms)

        // Smooth short transients so bars remain legible without jitter.
        let smoothing = 0.24
        smoothedInputLevel = (1 - smoothing) * smoothedInputLevel + (smoothing * normalized)

        let now = ProcessInfo.processInfo.systemUptime
        guard now - lastInputLevelDispatchedAtUptime >= minInputLevelDispatchInterval else {
            return
        }
        if lastDispatchedInputLevel >= 0,
            abs(smoothedInputLevel - lastDispatchedInputLevel) < minInputLevelDeltaForDispatch,
            smoothedInputLevel > 0.02
        {
            return
        }
        lastInputLevelDispatchedAtUptime = now
        lastDispatchedInputLevel = smoothedInputLevel
        dispatchInputAudioLevelToMain(smoothedInputLevel)
    }

    private func rmsLevel(from buffer: AVAudioPCMBuffer) -> Double {
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return 0 }

        if let channels = buffer.floatChannelData {
            let channelCount = Int(buffer.format.channelCount)
            guard channelCount > 0 else { return 0 }
            let sampleStride = frameCount > 512 ? 2 : 1

            var sumSquares = 0.0
            var sampleCount = 0
            for frameIndex in stride(from: 0, to: frameCount, by: sampleStride) {
                var frameSample = 0.0
                for channelIndex in 0..<channelCount {
                    frameSample += Double(channels[channelIndex][frameIndex])
                }
                frameSample /= Double(channelCount)
                sumSquares += frameSample * frameSample
                sampleCount += 1
            }
            guard sampleCount > 0 else { return 0 }
            return sqrt(sumSquares / Double(sampleCount))
        }

        if let channels = buffer.int16ChannelData {
            let channelCount = Int(buffer.format.channelCount)
            guard channelCount > 0 else { return 0 }
            let sampleStride = frameCount > 512 ? 2 : 1

            var sumSquares = 0.0
            var sampleCount = 0
            for frameIndex in stride(from: 0, to: frameCount, by: sampleStride) {
                var frameSample = 0.0
                for channelIndex in 0..<channelCount {
                    frameSample += Double(channels[channelIndex][frameIndex]) / Double(Int16.max)
                }
                frameSample /= Double(channelCount)
                sumSquares += frameSample * frameSample
                sampleCount += 1
            }
            guard sampleCount > 0 else { return 0 }
            return sqrt(sumSquares / Double(sampleCount))
        }

        return 0
    }

    private func normalizeAudioLevel(_ rms: Double) -> Double {
        guard rms > 0 else { return 0 }
        let db = 20 * log10(rms)
        let clampedDb = min(0, max(inputLevelFloorDb, db))
        return (clampedDb - inputLevelFloorDb) / abs(inputLevelFloorDb)
    }

    private func dispatchInputAudioLevelToMain(_ level: Double) {
        let handler = inputAudioLevelHandler
        guard let handler else { return }
        if Thread.isMainThread {
            handler(level)
            return
        }

        let mainRunLoop = CFRunLoopGetMain()
        CFRunLoopPerformBlock(mainRunLoop, CFRunLoopMode.commonModes.rawValue) {
            handler(level)
        }
        CFRunLoopWakeUp(mainRunLoop)
    }
}
