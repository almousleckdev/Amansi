import AVFoundation

final class RingbackTone {
    private let file: URL?
    private var player: AVAudioPlayer?
    private var wanted = false
    private var speaker = false
    private var sessionActive = false

    init(file: URL?) {
        self.file = file
    }

    func play(speaker: Bool) {
        wanted = true
        self.speaker = speaker
        follow()
    }

    func stop() {
        wanted = false
        follow()
    }

    func sessionChanged(active: Bool) {
        sessionActive = active
        follow()
    }

    private func follow() {
        guard wanted, sessionActive, let file else {
            player?.stop()
            player = nil
            return
        }
        try? AVAudioSession.sharedInstance().overrideOutputAudioPort(speaker ? .speaker : .none)
        guard player == nil else { return }
        player = try? AVAudioPlayer(contentsOf: file)
        player?.numberOfLoops = -1
        player?.play()
    }
}
