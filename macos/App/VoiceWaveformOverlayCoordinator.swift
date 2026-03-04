import Combine
import FlowCore
import Foundation

@MainActor
final class VoiceWaveformOverlayCoordinator {
    private let overlayController: VoiceWaveformOverlayController
    private var cancellables = Set<AnyCancellable>()

    init(container: AppContainer) {
        overlayController = VoiceWaveformOverlayController(container: container)

        Publishers.CombineLatest3(
            container.$isHoldToTalkFinalizingWaveformVisible,
            container.$isListening,
            container.$finalTranscriptCommitState
        )
        .map { isFinalizingVisible, isListening, finalCommitState in
            isListening || (isFinalizingVisible && finalCommitState == .pending)
        }
        .removeDuplicates()
        .receive(on: DispatchQueue.main)
        .sink { [weak self] shouldShow in
            self?.overlayController.setVisible(shouldShow)
        }
        .store(in: &cancellables)
    }
}
