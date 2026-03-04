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
    public let stopTailCaptureDelayMs = 200
    public private(set) var prefersOnDeviceRecognition: Bool = true
    public private(set) var languageCode: String

    private let audioEngine = AVAudioEngine()
    private let inputLevelFloorDb = -55.0
    private let minInputLevelDispatchInterval = 1.0 / 30.0
    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var smoothedInputLevel = 0.0
    private var lastInputLevelDispatchedAtUptime = 0.0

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
        request.requiresOnDeviceRecognition = prefersOnDeviceRecognition
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        smoothedInputLevel = 0
        lastInputLevelDispatchedAtUptime = 0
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
                self.stopDictation()
            }
        }
    }

    public func stopDictation() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        smoothedInputLevel = 0
        lastInputLevelDispatchedAtUptime = 0
        dispatchInputAudioLevelToMain(0)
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
        lastInputLevelDispatchedAtUptime = now
        dispatchInputAudioLevelToMain(smoothedInputLevel)
    }

    private func rmsLevel(from buffer: AVAudioPCMBuffer) -> Double {
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return 0 }

        if let channels = buffer.floatChannelData {
            let channelCount = Int(buffer.format.channelCount)
            guard channelCount > 0 else { return 0 }

            var sumSquares = 0.0
            for frameIndex in 0..<frameCount {
                var frameSample = 0.0
                for channelIndex in 0..<channelCount {
                    frameSample += Double(channels[channelIndex][frameIndex])
                }
                frameSample /= Double(channelCount)
                sumSquares += frameSample * frameSample
            }
            return sqrt(sumSquares / Double(frameCount))
        }

        if let channels = buffer.int16ChannelData {
            let channelCount = Int(buffer.format.channelCount)
            guard channelCount > 0 else { return 0 }

            var sumSquares = 0.0
            for frameIndex in 0..<frameCount {
                var frameSample = 0.0
                for channelIndex in 0..<channelCount {
                    frameSample += Double(channels[channelIndex][frameIndex]) / Double(Int16.max)
                }
                frameSample /= Double(channelCount)
                sumSquares += frameSample * frameSample
            }
            return sqrt(sumSquares / Double(frameCount))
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
