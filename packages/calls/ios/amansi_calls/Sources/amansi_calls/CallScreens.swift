import AVFoundation
import CallKit

final class CallScreens: NSObject {
    private let events: CallEvents
    private let ringback: RingbackTone
    private let provider: CXProvider
    private let controller = CXCallController()
    private var calls: [UUID: CallProgress] = [:]

    init(events: CallEvents, ringback: RingbackTone) {
        self.events = events
        self.ringback = ringback
        let configuration = CXProviderConfiguration()
        configuration.supportsVideo = false
        configuration.maximumCallGroups = 1
        configuration.maximumCallsPerCallGroup = 1
        configuration.supportedHandleTypes = [.generic]
        configuration.includesCallsInRecents = false
        provider = CXProvider(configuration: configuration)
        super.init()
        provider.setDelegate(self, queue: nil)
    }

    func showIncoming(_ callId: UUID, name: String, completion: @escaping (Bool) -> Void) {
        let known = calls[callId] != nil
        if known {
            provider.reportCall(with: callId, updated: update(name: name))
        } else {
            calls[callId] = CallProgress(outgoing: false)
        }
        provider.reportNewIncomingCall(with: callId, update: update(name: name)) { [weak self] error in
            let shown = known || error == nil
            if !shown { self?.calls[callId] = nil }
            completion(shown)
        }
    }

    func rename(_ callId: UUID, name: String) -> Bool {
        guard calls[callId] != nil else { return false }
        provider.reportCall(with: callId, updated: update(name: name))
        return true
    }

    func showOutgoing(_ callId: UUID, name: String, completion: @escaping (Bool) -> Void) {
        calls[callId] = CallProgress(outgoing: true)
        let action = CXStartCallAction(call: callId, handle: CXHandle(type: .generic, value: name))
        controller.request(CXTransaction(action: action)) { [weak self] error in
            DispatchQueue.main.async {
                guard let self else { return }
                if error == nil {
                    self.provider.reportCall(with: callId, updated: self.update(name: name))
                } else {
                    self.calls[callId] = nil
                }
                completion(error == nil)
            }
        }
    }

    func showConnected(_ callId: UUID) {
        guard calls[callId]?.outgoing == true else { return }
        provider.reportOutgoingCall(with: callId, connectedAt: Date())
    }

    func setMuted(_ callId: UUID, muted: Bool) {
        guard calls[callId] != nil else { return }
        controller.request(CXTransaction(action: CXSetMutedCallAction(call: callId, muted: muted))) { _ in }
    }

    func end(_ callId: UUID, reason: CXCallEndedReason = .remoteEnded) {
        guard calls.removeValue(forKey: callId) != nil else { return }
        provider.reportCall(with: callId, endedAt: Date(), reason: reason)
    }

    func endUnanswered(_ callId: UUID) {
        guard calls[callId]?.answered == false else { return }
        end(callId, reason: .unanswered)
    }

    func endAll() {
        calls.keys.forEach { end($0) }
    }

    private func update(name: String) -> CXCallUpdate {
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .generic, value: name)
        update.localizedCallerName = name
        update.hasVideo = false
        update.supportsHolding = false
        update.supportsGrouping = false
        update.supportsUngrouping = false
        update.supportsDTMF = false
        return update
    }

    private func prepareAudio() {
        try? AVAudioSession.sharedInstance().setCategory(
            .playAndRecord,
            mode: .voiceChat,
            options: [.allowBluetoothHFP, .allowBluetoothA2DP]
        )
    }
}

extension CallScreens: CXProviderDelegate {
    func providerDidReset(_ provider: CXProvider) {
        let interrupted = calls.keys
        calls = [:]
        interrupted.forEach { events.sendCall("ended", $0) }
    }

    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        guard calls[action.callUUID] != nil else { return action.fail() }
        prepareAudio()
        provider.reportOutgoingCall(with: action.callUUID, startedConnectingAt: Date())
        action.fulfill()
    }

    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        guard calls[action.callUUID] != nil else { return action.fail() }
        calls[action.callUUID]?.answered = true
        prepareAudio()
        events.sendCall("answered", action.callUUID)
        action.fulfill()
    }

    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        if let call = calls.removeValue(forKey: action.callUUID) {
            events.sendCall(call.outgoing || call.answered ? "ended" : "declined", action.callUUID)
        }
        action.fulfill()
    }

    func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
        events.sendCall(action.isMuted ? "muted" : "unmuted", action.callUUID)
        action.fulfill()
    }

    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        ringback.sessionChanged(active: true)
        events.send("audio", ["active": true])
    }

    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        ringback.sessionChanged(active: false)
        events.send("audio", ["active": false])
    }
}
