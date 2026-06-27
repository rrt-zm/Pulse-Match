import AVFoundation

@MainActor
final class AudioService {
    private let engine = AVAudioEngine()
    private let sfxPlayer = AVAudioPlayerNode()
    private let musicPlayer = AVAudioPlayerNode()
    private var started = false
    private var soundEnabled = true
    private var musicEnabled = true

    private let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
    private var musicBuffer: AVAudioPCMBuffer?

    init() {
        configureSession()
        attachNodes()
    }

    func update(soundEnabled: Bool, musicEnabled: Bool) {
        self.soundEnabled = soundEnabled
        self.musicEnabled = musicEnabled
        if musicEnabled {
            startMusic()
        } else {
            musicPlayer.stop()
        }
    }

    private func configureSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
        }
    }

    private func attachNodes() {
        engine.attach(sfxPlayer)
        engine.attach(musicPlayer)
        engine.connect(sfxPlayer, to: engine.mainMixerNode, format: format)
        engine.connect(musicPlayer, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.85
    }

    private func ensureStarted() {
        guard !started else { return }
        do {
            try engine.start()
            started = true
        } catch {
            started = false
        }
    }

    func resume() {
        ensureStarted()
        if musicEnabled {
            startMusic()
        }
    }

    func pauseMusic() {
        musicPlayer.pause()
    }

    private func startMusic() {
        ensureStarted()
        guard started else { return }
        if musicBuffer == nil {
            musicBuffer = makePadLoop()
        }
        guard let buffer = musicBuffer else { return }
        if !musicPlayer.isPlaying {
            musicPlayer.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
            musicPlayer.volume = 0.32
            musicPlayer.play()
        }
    }

    enum Cue {
        case hit
        case shift
        case modifier
        case gameOver
        case tap
        case reward
        case nearMiss
    }

    func play(_ cue: Cue, streak: Int = 0) {
        guard soundEnabled else { return }
        ensureStarted()
        guard started else { return }
        let buffer: AVAudioPCMBuffer
        switch cue {
        case .hit:
            let semis = min(24, streak)
            buffer = makeTone(frequency: 523.25 * pow(2.0, Double(semis) / 24.0), duration: 0.10, volume: 0.35, wave: .triangle)
        case .shift:
            buffer = makeTone(frequency: 392, duration: 0.16, volume: 0.28, wave: .sine)
        case .modifier:
            buffer = makeChord(frequencies: [330, 415, 494], duration: 0.32, volume: 0.3)
        case .gameOver:
            buffer = makeSweep(from: 440, to: 110, duration: 0.55, volume: 0.4)
        case .tap:
            buffer = makeTone(frequency: 660, duration: 0.05, volume: 0.22, wave: .square)
        case .reward:
            buffer = makeChord(frequencies: [523, 659, 784, 1046], duration: 0.45, volume: 0.34)
        case .nearMiss:
            buffer = makeTone(frequency: 220, duration: 0.09, volume: 0.25, wave: .sawtooth)
        }
        sfxPlayer.scheduleBuffer(buffer, at: nil, options: [.interrupts], completionHandler: nil)
        if !sfxPlayer.isPlaying {
            sfxPlayer.play()
        }
    }

    private enum Wave {
        case sine
        case triangle
        case square
        case sawtooth
    }

    private func sample(_ wave: Wave, phase: Double) -> Double {
        let t = phase.truncatingRemainder(dividingBy: 1)
        switch wave {
        case .sine:
            return sin(2 * Double.pi * t)
        case .triangle:
            return 4 * abs(t - 0.5) - 1
        case .square:
            return t < 0.5 ? 1 : -1
        case .sawtooth:
            return 2 * t - 1
        }
    }

    private func makeTone(frequency: Double, duration: Double, volume: Double, wave: Wave) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let left = buffer.floatChannelData![0]
        let right = buffer.floatChannelData![1]
        for frame in 0..<Int(frames) {
            let time = Double(frame) / format.sampleRate
            let env = envelope(time: time, duration: duration)
            let value = Float(sample(wave, phase: frequency * time) * volume * env)
            left[frame] = value
            right[frame] = value
        }
        return buffer
    }

    private func makeChord(frequencies: [Double], duration: Double, volume: Double) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let left = buffer.floatChannelData![0]
        let right = buffer.floatChannelData![1]
        let perVoice = volume / Double(max(1, frequencies.count))
        for frame in 0..<Int(frames) {
            let time = Double(frame) / format.sampleRate
            let env = envelope(time: time, duration: duration)
            var acc = 0.0
            for freq in frequencies {
                acc += sample(.sine, phase: freq * time) * perVoice
            }
            let value = Float(acc * env)
            left[frame] = value
            right[frame] = value
        }
        return buffer
    }

    private func makeSweep(from start: Double, to end: Double, duration: Double, volume: Double) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let left = buffer.floatChannelData![0]
        let right = buffer.floatChannelData![1]
        var phase = 0.0
        for frame in 0..<Int(frames) {
            let time = Double(frame) / format.sampleRate
            let progress = time / duration
            let freq = start + (end - start) * progress
            phase += freq / format.sampleRate
            let env = envelope(time: time, duration: duration)
            let value = Float(sample(.triangle, phase: phase) * volume * env)
            left[frame] = value
            right[frame] = value
        }
        return buffer
    }

    private func makePadLoop() -> AVAudioPCMBuffer {
        let duration = 8.0
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let left = buffer.floatChannelData![0]
        let right = buffer.floatChannelData![1]
        let voices: [Double] = [110, 164.81, 220, 329.63]
        for frame in 0..<Int(frames) {
            let time = Double(frame) / format.sampleRate
            let lfo = 0.5 + 0.5 * sin(2 * Double.pi * time / duration)
            var acc = 0.0
            for (index, freq) in voices.enumerated() {
                let detune = 1 + sin(time * 0.2 + Double(index)) * 0.002
                acc += sin(2 * Double.pi * freq * detune * time) * 0.12
            }
            let value = Float(acc * (0.4 + 0.6 * lfo))
            left[frame] = value
            right[frame] = value
        }
        return buffer
    }

    private func envelope(time: Double, duration: Double) -> Double {
        let attack = 0.008
        let release = duration * 0.6
        if time < attack {
            return time / attack
        }
        let remaining = duration - time
        if remaining < release {
            return max(0, remaining / release)
        }
        return 1
    }
}
