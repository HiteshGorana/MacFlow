import Combine
import FlowCore
import Foundation

@MainActor
final class VoiceWaveformOverlayCoordinator {
    private let overlayController: VoiceWaveformOverlayController
    private var cancellables = Set<AnyCancellable>()

    init(container: AppContainer) {
        overlayController = VoiceWaveformOverlayController(container: container)

        Publishers.CombineLatest4(
            container.$isHoldToTalkActive,
            container.$isHoldToTalkFinalizingWaveformVisible,
            container.$isListening,
            container.$finalTranscriptCommitState
        )
        .map { isHoldToTalkActive, isFinalizingVisible, isListening, finalCommitState in
            isHoldToTalkActive || (isFinalizingVisible && !isListening && finalCommitState == .pending)
        }
        .removeDuplicates()
        .receive(on: DispatchQueue.main)
        .sink { [weak self] shouldShow in
            self?.overlayController.setVisible(shouldShow)
        }
        .store(in: &cancellables)
    }
}
