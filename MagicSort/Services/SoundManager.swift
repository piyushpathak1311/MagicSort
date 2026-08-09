import AVFoundation

@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var isPrepared = false

    var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: Keys.enabled) == nil { return true }
            return UserDefaults.standard.bool(forKey: Keys.enabled)
        }
        set { UserDefaults.standard.set(newValue, forKey: Keys.enabled) }
    }

    private enum Keys {
        static let enabled = "soundEnabled"
    }

    private init() {}

    func prepare() {
        guard !isPrepared else { return }

        engine.attach(player)
        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        engine.connect(player, to: engine.mainMixerNode, format: format)

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            try engine.start()
            isPrepared = true
        } catch {
            isPrepared = false
        }
    }

    func playSelect() {
        playTone(startFrequency: 740, endFrequency: 980, duration: 0.07, volume: 0.22)
    }

    func playPour() {
        playTone(startFrequency: 380, endFrequency: 220, duration: 0.28, volume: 0.34)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { [weak self] in
            self?.playTone(startFrequency: 310, endFrequency: 180, duration: 0.18, volume: 0.18)
        }
    }

    func playCap() {
        playTone(startFrequency: 920, endFrequency: 640, duration: 0.11, volume: 0.28)
    }

    func playUnlock() {
        playTone(startFrequency: 420, endFrequency: 760, duration: 0.14, volume: 0.26)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.playTone(startFrequency: 680, endFrequency: 980, duration: 0.12, volume: 0.22)
        }
    }

    func playWin() {
        playTone(startFrequency: 520, endFrequency: 780, duration: 0.12, volume: 0.26)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.playTone(startFrequency: 660, endFrequency: 980, duration: 0.16, volume: 0.28)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in
            self?.playTone(startFrequency: 880, endFrequency: 1_180, duration: 0.22, volume: 0.24)
        }
    }

    func playError() {
        playTone(startFrequency: 220, endFrequency: 140, duration: 0.14, volume: 0.3)
    }

    private func playTone(
        startFrequency: Float,
        endFrequency: Float,
        duration: TimeInterval,
        volume: Float
    ) {
        guard isEnabled else { return }
        prepare()
        guard isPrepared,
              let buffer = makeBuffer(
                startFrequency: startFrequency,
                endFrequency: endFrequency,
                duration: duration,
                volume: volume
              ) else { return }

        if !player.isPlaying {
            player.play()
        }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts)
    }

    private func makeBuffer(
        startFrequency: Float,
        endFrequency: Float,
        duration: TimeInterval,
        volume: Float
    ) -> AVAudioPCMBuffer? {
        let sampleRate = 44_100.0
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?.pointee else { return nil }

        buffer.frameLength = frameCount

        for frame in 0..<Int(frameCount) {
            let progress = Float(frame) / Float(frameCount)
            let time = Float(frame) / Float(sampleRate)
            let frequency = startFrequency + (endFrequency - startFrequency) * progress
            let attack = min(progress * 8, 1)
            let release = max(0, 1 - progress * 1.15)
            let envelope = attack * release
            channel[frame] = sin(2 * .pi * frequency * time) * volume * envelope
        }

        return buffer
    }
}

enum SoundManagerBridge {
    static func selection() { Task { @MainActor in SoundManager.shared.playSelect() } }
    static func pour() { Task { @MainActor in SoundManager.shared.playPour() } }
    static func cap() { Task { @MainActor in SoundManager.shared.playCap() } }
    static func unlock() { Task { @MainActor in SoundManager.shared.playUnlock() } }
    static func win() { Task { @MainActor in SoundManager.shared.playWin() } }
    static func error() { Task { @MainActor in SoundManager.shared.playError() } }
}
