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
    ConfidenceMetadataStreamingService
{
    public var partialTranscriptHandler: ((String, Double) -> Void)?
    public var transcriptConfidenceHandler: ((String, Double, [TranscriptConfidenceSpan]) -> Void)?

    public var supportsOnDeviceRecognition: Bool {
        recognizer?.supportsOnDeviceRecognition ?? false
    }

    public let storesRawAudioByDefault = false
    public let stopTailCaptureDelayMs = 200
    public private(set) var prefersOnDeviceRecognition: Bool = true
    public private(set) var languageCode: String

    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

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
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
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
    }
}
