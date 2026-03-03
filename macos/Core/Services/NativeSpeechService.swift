import AVFoundation
import Foundation
import Speech

public final class NativeSpeechService:
    SpeechService,
    OnDeviceRecognitionConfigurableSpeechService,
    PartialTranscriptionStreamingService
{
    public var partialTranscriptHandler: ((String, Double) -> Void)?

    public var supportsOnDeviceRecognition: Bool {
        recognizer?.supportsOnDeviceRecognition ?? false
    }

    public private(set) var prefersOnDeviceRecognition: Bool = true

    private let audioEngine = AVAudioEngine()
    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let localeIdentifier: String

    public init(localeIdentifier: String = Locale.current.identifier) {
        self.localeIdentifier = localeIdentifier
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier))
    }

    public func setPrefersOnDeviceRecognition(_ isPreferred: Bool) {
        prefersOnDeviceRecognition = isPreferred
    }

    public func startDictation() throws {
        guard recognitionTask == nil else { throw FlowBootstrapError.alreadyListening }

        if recognizer == nil {
            recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier))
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
                self.partialTranscriptHandler?(text, stability)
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
