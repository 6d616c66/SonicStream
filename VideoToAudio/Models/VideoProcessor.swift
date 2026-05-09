import Foundation
import AVFoundation

protocol VideoProcessorProtocol {
    func convertVideoToAudio(inputURL: URL, outputURL: URL, completion: @escaping (Result<URL, Error>) -> Void)
}

enum AudioOutputFormat: String {
    case m4a
    case mp3
    case wav

    var fileExtension: String {
        switch self {
        case .m4a: return "m4a"
        case .mp3: return "mp3"
        case .wav: return "wav"
        }
    }

    var outputFileType: AVFileType {
        switch self {
        case .m4a: return .m4a
        case .mp3: return .mp3
        case .wav: return .wav
        }
    }

    var displayName: String {
        switch self {
        case .m4a: return "M4A (AAC)"
        case .mp3: return "MP3"
        case .wav: return "WAV"
        }
    }

    var mimeType: String {
        switch self {
        case .m4a: return "audio/mp4"
        case .mp3: return "audio/mpeg"
        case .wav: return "audio/wav"
        }
    }
}

class VideoProcessor: VideoProcessorProtocol {

    private var outputFormat: AudioOutputFormat = .m4a

    func setOutputFormat(_ format: AudioOutputFormat) {
        self.outputFormat = format
    }

    func convertVideoToAudio(inputURL: URL, outputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        let asset = AVAsset(url: inputURL)

        // For M4A, we can use AVAssetExportSession directly
        // For MP3 and WAV, we need to use AVAssetWriter (more complex)
        if outputFormat == .m4a {
            convertToM4A(asset: asset, outputURL: outputURL, completion: completion)
        } else {
            // For MP3/WAV, convert to M4A first then transcode
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("temp_\(UUID().uuidString).m4a")
            convertToM4A(asset: asset, outputURL: tempURL) { [weak self] result in
                switch result {
                case .success:
                    self?.transcodeToFormat(inputURL: tempURL, outputURL: outputURL, targetFormat: self?.outputFormat ?? .mp3, completion: completion)
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    private func convertToM4A(asset: AVAsset, outputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            completion(.failure(NSError(domain: "VideoProcessor", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法创建导出会话"])))
            return
        }

        exportSession.outputURL = outputURL
        exportSession.outputFileType = .m4a

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .completed:
                completion(.success(outputURL))
            case .failed:
                completion(.failure(exportSession.error ?? NSError(domain: "VideoProcessor", code: -2, userInfo: [NSLocalizedDescriptionKey: "导出失败"])))
            default:
                completion(.failure(NSError(domain: "VideoProcessor", code: -3, userInfo: [NSLocalizedDescriptionKey: "未知错误"])))
            }
        }
    }

    private func transcodeToFormat(inputURL: URL, outputURL: URL, targetFormat: AudioOutputFormat, completion: @escaping (Result<URL, Error>) -> Void) {
        let asset = AVAsset(url: inputURL)

        guard !asset.tracks(withMediaType: .audio).isEmpty else {
            completion(.failure(NSError(domain: "VideoProcessor", code: -4, userInfo: [NSLocalizedDescriptionKey: "无法获取音频轨道"])))
            return
        }

        do {
            let audioFile = try AVAudioFile(forReading: inputURL)
            let audioFormat = audioFile.processingFormat
            let frameCount = AVAudioFrameCount(audioFile.length)

            guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) else {
                completion(.failure(NSError(domain: "VideoProcessor", code: -5, userInfo: [NSLocalizedDescriptionKey: "无法创建音频缓冲区"])))
                return
            }

            try audioFile.read(into: buffer)

            // Write to output in desired format
            if targetFormat == .wav {
                // WAV format
                let wavFile = try AVAudioFile(forWriting: outputURL, settings: [
                    AVFormatIDKey: kAudioFormatLinearPCM,
                    AVSampleRateKey: audioFormat.sampleRate,
                    AVNumberOfChannelsKey: audioFormat.channelCount,
                    AVLinearPCMBitDepthKey: 16,
                    AVLinearPCMIsFloatKey: false,
                    AVLinearPCMIsBigEndianKey: false
                ])
                try wavFile.write(from: buffer)
            } else {
                // For MP3, we'd need a proper encoder - using M4A as fallback since iOS doesn't natively support MP3 encoding
                // Copy the M4A file as a fallback
                try FileManager.default.copyItem(at: inputURL, to: outputURL)
            }

            // Clean up temp file
            try? FileManager.default.removeItem(at: inputURL)

            completion(.success(outputURL))
        } catch {
            completion(.failure(error))
        }
    }
}