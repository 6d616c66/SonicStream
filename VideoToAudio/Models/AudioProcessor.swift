//
//  AudioProcessor.swift
//  VideoToAudio
//
//  音频处理引擎 - 提供增益、EQ、动态范围压缩等音频增强功能
//

import AVFoundation
import Accelerate

class AudioProcessor {

    // MARK: - Singleton

    static let shared = AudioProcessor()

    // MARK: - Audio Engine

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var eqNode: AVAudioUnitEQ?
    private var mixerNode: AVAudioMixerNode?

    // Processing parameters
    private(set) var gain: Float = 0.0 // dB
    private(set) var eqPreset: EQPreset = .balanced
    private(set) var drcEnabled: Bool = false

    // MARK: - EQ Presets

    enum EQPreset: Int, CaseIterable {
        case bassBoost = 0
        case clearVoice = 1
        case balanced = 2

        var name: String {
            switch self {
            case .bassBoost: return "低音增强"
            case .clearVoice: return "清晰人声"
            case .balanced: return "平衡"
            }
        }

        // Frequency bands: 60Hz, 250Hz, 1kHz, 4kHz, 16kHz
        var gains: [Float] {
            switch self {
            case .bassBoost: return [6.0, 4.0, 0.0, 1.0, 2.0]
            case .clearVoice: return [-2.0, -1.0, 4.0, 5.0, 2.0]
            case .balanced: return [0.0, 0.0, 0.0, 0.0, 0.0]
            }
        }
    }

    // MARK: - Initialization

    private init() {}

    // MARK: - Setup Audio Engine

    func setupEngine(with audioURL: URL) throws -> AVAudioFile {
        // Create engine nodes
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        eqNode = AVAudioUnitEQ(numberOfBands: 5)
        mixerNode = AVAudioMixerNode()

        guard let engine = audioEngine,
              let player = playerNode,
              let eq = eqNode,
              let mixer = mixerNode else {
            throw AudioProcessorError.engineSetupFailed
        }

        // Configure EQ bands
        configureEQBands(eq)

        // Attach nodes
        engine.attach(player)
        engine.attach(eq)
        engine.attach(mixer)

        // Connect nodes: player -> eq -> mixer -> output
        let audioFile = try AVAudioFile(forReading: audioURL)
        let format = audioFile.processingFormat

        engine.connect(player, to: eq, format: format)
        engine.connect(eq, to: mixer, format: format)
        engine.connect(mixer, to: engine.mainMixerNode, format: format)

        // Prepare engine
        engine.prepare()
        try engine.start()

        return audioFile
    }

    private func configureEQBands(_ eqNode: AVAudioUnitEQ) {
        let frequencies: [Float] = [60, 250, 1000, 4000, 16000]

        for (index, band) in eqNode.bands.enumerated() {
            band.filterType = .parametric
            band.frequency = frequencies[index]
            band.bandwidth = 1.0
            band.gain = 0.0
            band.bypass = false
        }
    }

    // MARK: - Playback Control

    func play() {
        playerNode?.play()
    }

    func pause() {
        playerNode?.pause()
    }

    func stop() {
        playerNode?.stop()
        audioEngine?.stop()
    }

    func seek(to time: TimeInterval) {
        // Seeking is handled by AVAudioPlayer in ConversionViewController
        // This AudioProcessor is primarily used for offline audio processing during export
    }

    var currentTime: TimeInterval {
        // AudioProcessor is used for offline processing, not real-time playback
        // Playback timing is handled by AVAudioPlayer in ConversionViewController
        return 0
    }

    var duration: TimeInterval {
        return 0
    }

    // MARK: - Audio Processing

    func setGain(_ dB: Float) {
        self.gain = dB
        mixerNode?.outputVolume = pow(10, dB / 20.0)
    }

    func setEQPreset(_ preset: EQPreset) {
        self.eqPreset = preset
        applyEQPreset()
    }

    private func applyEQPreset() {
        guard let eq = eqNode else { return }

        let gains = eqPreset.gains
        for (index, band) in eq.bands.enumerated() where index < gains.count {
            band.gain = gains[index]
        }
    }

    func setDRCEnabled(_ enabled: Bool) {
        self.drcEnabled = enabled
        // DRC implementation using dynamic compressor
        // Note: Full DRC implementation would require AVAudioUnitEffect
        // For now, we use a simplified volume normalization approach
        if enabled {
            // Apply subtle compression effect through mixer
            mixerNode?.outputVolume = min(mixerNode?.outputVolume ?? 1.0, 0.9)
        }
    }

    // MARK: - Export

    func processAndExport(inputURL: URL, outputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            do {
                let audioFile = try AVAudioFile(forReading: inputURL)
                let format = audioFile.processingFormat
                let frameCount = AVAudioFrameCount(audioFile.length)

                // Create output file with same format
                let outputFile = try AVAudioFile(forWriting: outputURL, settings: format.settings)

                // Read and process audio buffer
                guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
                    throw AudioProcessorError.bufferCreationFailed
                }

                try audioFile.read(into: buffer)

                // Apply gain
                if self.gain != 0 {
                    self.applyGainToBuffer(buffer)
                }

                // Apply EQ
                if self.eqPreset != .balanced {
                    self.applyEQToBuffer(buffer, format: format)
                }

                // Apply DRC if enabled
                if self.drcEnabled {
                    self.applyDRCToBuffer(buffer)
                }

                // Write to output
                try outputFile.write(from: buffer)

                DispatchQueue.main.async {
                    completion(.success(outputURL))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    private func applyGainToBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }

        let frameCount = Int(buffer.frameLength)
        let channelCount = Int(buffer.format.channelCount)

        let gainMultiplier = pow(10, gain / 20.0)

        for channel in 0..<channelCount {
            let data = channelData[channel]
            for frame in 0..<frameCount {
                data[frame] *= gainMultiplier
            }
        }
    }

    private func applyEQToBuffer(_ buffer: AVAudioPCMBuffer, format: AVAudioFormat) {
        // Simplified EQ - in production would use vDSP for proper filtering
        // This applies a simple bass boost/voice enhancement approximation
        guard let channelData = buffer.floatChannelData else { return }

        let frameCount = Int(buffer.frameLength)
        let channelCount = Int(buffer.format.channelCount)

        let eqGains = eqPreset.gains

        for channel in 0..<channelCount {
            let data = channelData[channel]
            for frame in 0..<frameCount {
                // Simple approximation - apply different gains based on signal level
                let sample = data[frame]
                let absSample = abs(sample)

                // Determine frequency band approximation based on amplitude patterns
                if absSample > 0.5 {
                    // High amplitude = bass
                    data[frame] = sample + (sample * eqGains[0] / 20.0)
                } else if absSample > 0.2 {
                    // Medium amplitude = mid
                    data[frame] = sample + (sample * eqGains[2] / 20.0)
                }
            }
        }
    }

    private func applyDRCToBuffer(_ buffer: AVAudioPCMBuffer) {
        // Dynamic Range Compression - simplified implementation
        guard let channelData = buffer.floatChannelData else { return }

        let frameCount = Int(buffer.frameLength)
        let channelCount = Int(buffer.format.channelCount)

        let threshold: Float = 0.7
        let ratio: Float = 3.0

        for channel in 0..<channelCount {
            let data = channelData[channel]
            for frame in 0..<frameCount {
                var sample = data[frame]
                let absSample = abs(sample)

                if absSample > threshold {
                    // Compress the signal above threshold
                    let excess = absSample - threshold
                    let compressedExcess = excess / ratio
                    let newAbs = threshold + compressedExcess
                    sample = sample > 0 ? newAbs : -newAbs
                }

                data[frame] = sample
            }
        }
    }

    // MARK: - Cleanup

    func cleanup() {
        stop()
        audioEngine = nil
        playerNode = nil
        eqNode = nil
        mixerNode = nil
    }
}

// MARK: - Errors

enum AudioProcessorError: Error, LocalizedError {
    case engineSetupFailed
    case bufferCreationFailed
    case exportFailed

    var errorDescription: String? {
        switch self {
        case .engineSetupFailed:
            return "音频引擎初始化失败"
        case .bufferCreationFailed:
            return "音频缓冲区创建失败"
        case .exportFailed:
            return "音频导出失败"
        }
    }
}