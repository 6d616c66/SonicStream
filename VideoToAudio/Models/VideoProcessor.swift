import Foundation
import AVFoundation
import lame

protocol VideoProcessorProtocol {
    func convertVideoToAudio(
        inputURL: URL,
        outputURL: URL,
        progressHandler: ((Float) -> Void)?,
        completion: @escaping (Result<URL, Error>) -> Void
    )
    func cancel()
}

extension VideoProcessorProtocol {
    func convertVideoToAudio(inputURL: URL, outputURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        convertVideoToAudio(inputURL: inputURL, outputURL: outputURL, progressHandler: nil, completion: completion)
    }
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
    private var currentExportSession: AVAssetExportSession?
    private var isCancelled = false

    func setOutputFormat(_ format: AudioOutputFormat) {
        self.outputFormat = format
    }

    func cancel() {
        isCancelled = true
        currentExportSession?.cancelExport()
    }

    func convertVideoToAudio(
        inputURL: URL,
        outputURL: URL,
        progressHandler: ((Float) -> Void)? = nil,
        completion: @escaping (Result<URL, Error>) -> Void
    ) {
        isCancelled = false
        let asset = AVAsset(url: inputURL)

        if outputFormat == .m4a {
            convertToM4A(asset: asset, outputURL: outputURL, progressHandler: progressHandler, completion: completion)
        } else {
            // For MP3/WAV, convert to M4A first then transcode
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("temp_\(UUID().uuidString).m4a")
            convertToM4A(asset: asset, outputURL: tempURL, progressHandler: { progress in
                progressHandler?(progress * 0.5)
            }) { [weak self] result in
                guard let self = self else { return }
                if self.isCancelled {
                    completion(.failure(NSError(domain: "VideoProcessor", code: -99, userInfo: [NSLocalizedDescriptionKey: "已取消转换"])))
                    return
                }
                switch result {
                case .success:
                    self.transcodeToFormat(
                        inputURL: tempURL,
                        outputURL: outputURL,
                        targetFormat: self.outputFormat,
                        progressHandler: { progress in
                            progressHandler?(0.5 + progress * 0.5)
                        },
                        completion: completion
                    )
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }

    private func convertToM4A(
        asset: AVAsset,
        outputURL: URL,
        progressHandler: ((Float) -> Void)?,
        completion: @escaping (Result<URL, Error>) -> Void
    ) {
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            completion(.failure(NSError(domain: "VideoProcessor", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法创建导出会话"])))
            return
        }

        exportSession.outputURL = outputURL
        exportSession.outputFileType = .m4a
        self.currentExportSession = exportSession

        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.main)
        timer.schedule(deadline: .now(), repeating: 0.1)
        timer.setEventHandler {
            let progress = exportSession.progress
            progressHandler?(progress)
        }
        timer.resume()

        exportSession.exportAsynchronously { [weak self] in
            timer.cancel()
            self?.currentExportSession = nil
            if self?.isCancelled == true {
                completion(.failure(NSError(domain: "VideoProcessor", code: -99, userInfo: [NSLocalizedDescriptionKey: "已取消转换"])))
                return
            }
            switch exportSession.status {
            case .completed:
                progressHandler?(1.0)
                completion(.success(outputURL))
            case .failed:
                completion(.failure(exportSession.error ?? NSError(domain: "VideoProcessor", code: -2, userInfo: [NSLocalizedDescriptionKey: "导出失败"])))
            default:
                completion(.failure(NSError(domain: "VideoProcessor", code: -3, userInfo: [NSLocalizedDescriptionKey: "未知错误"])))
            }
        }
    }

    private func transcodeToFormat(
        inputURL: URL,
        outputURL: URL,
        targetFormat: AudioOutputFormat,
        progressHandler: ((Float) -> Void)?,
        completion: @escaping (Result<URL, Error>) -> Void
    ) {
        if isCancelled {
            completion(.failure(NSError(domain: "VideoProcessor", code: -99, userInfo: [NSLocalizedDescriptionKey: "已取消转换"])))
            return
        }

        let asset = AVAsset(url: inputURL)

        guard !asset.tracks(withMediaType: .audio).isEmpty else {
            completion(.failure(NSError(domain: "VideoProcessor", code: -4, userInfo: [NSLocalizedDescriptionKey: "无法获取音频轨道"])))
            return
        }

        do {
            let audioFile = try AVAudioFile(forReading: inputURL)
            let audioFormat = audioFile.processingFormat
            let totalLength = audioFile.length

            guard totalLength > 0 else {
                completion(.failure(NSError(domain: "VideoProcessor", code: -9, userInfo: [NSLocalizedDescriptionKey: "音频文件为空"])))
                return
            }

            let chunkSize: AVAudioFrameCount = 32768
            guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: chunkSize) else {
                completion(.failure(NSError(domain: "VideoProcessor", code: -5, userInfo: [NSLocalizedDescriptionKey: "无法创建音频缓冲区"])))
                return
            }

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
                
                while audioFile.framePosition < totalLength {
                    if isCancelled {
                        completion(.failure(NSError(domain: "VideoProcessor", code: -99, userInfo: [NSLocalizedDescriptionKey: "已取消转换"])))
                        return
                    }
                    let framesToRead = min(chunkSize, AVAudioFrameCount(totalLength - audioFile.framePosition))
                    try audioFile.read(into: buffer, frameCount: framesToRead)
                    try wavFile.write(from: buffer)
                    
                    let progress = Float(audioFile.framePosition) / Float(totalLength)
                    progressHandler?(progress)
                }
            } else if targetFormat == .mp3 {
                // MP3 format using LAME
                let sampleRate = Int32(audioFormat.sampleRate)
                let channels = Int32(audioFormat.channelCount)
                
                guard let lame = lame_init() else {
                    completion(.failure(NSError(domain: "VideoProcessor", code: -6, userInfo: [NSLocalizedDescriptionKey: "无法初始化 LAME 编码器"])))
                    return
                }
                
                lame_set_in_samplerate(lame, sampleRate)
                lame_set_num_channels(lame, channels)
                lame_set_quality(lame, 2) // High quality
                lame_set_brate(lame, 320) // 320kbps CBR
                lame_init_params(lame)
                
                defer {
                    lame_close(lame)
                }

                if FileManager.default.fileExists(atPath: outputURL.path) {
                    try? FileManager.default.removeItem(at: outputURL)
                }
                FileManager.default.createFile(atPath: outputURL.path, contents: nil, attributes: nil)
                let fileHandle = try FileHandle(forWritingTo: outputURL)
                defer {
                    try? fileHandle.close()
                }
                
                while audioFile.framePosition < totalLength {
                    if isCancelled {
                        completion(.failure(NSError(domain: "VideoProcessor", code: -99, userInfo: [NSLocalizedDescriptionKey: "已取消转换"])))
                        return
                    }
                    let framesToRead = min(chunkSize, AVAudioFrameCount(totalLength - audioFile.framePosition))
                    try audioFile.read(into: buffer, frameCount: framesToRead)
                    
                    guard let channelData = buffer.floatChannelData else {
                        completion(.failure(NSError(domain: "VideoProcessor", code: -7, userInfo: [NSLocalizedDescriptionKey: "无法获取音频通道数据"])))
                        return
                    }
                    
                    let pcmL = channelData[0]
                    let pcmR = channels > 1 ? channelData[1] : channelData[0]
                    
                    let mp3BufferSize = Int(1.25 * Double(framesToRead) + 7200)
                    var mp3Buffer = [UInt8](repeating: 0, count: mp3BufferSize)
                    
                    let bytesEncoded = mp3Buffer.withUnsafeMutableBufferPointer { mp3Ptr -> Int32 in
                        return lame_encode_buffer_ieee_float(lame, pcmL, pcmR, Int32(framesToRead), mp3Ptr.baseAddress, Int32(mp3BufferSize))
                    }
                    
                    if bytesEncoded < 0 {
                        completion(.failure(NSError(domain: "VideoProcessor", code: -8, userInfo: [NSLocalizedDescriptionKey: "LAME 编码失败: \(bytesEncoded)"])))
                        return
                    }
                    
                    if bytesEncoded > 0 {
                        let dataToWrite = Data(bytes: mp3Buffer, count: Int(bytesEncoded))
                        if #available(iOS 13.4, *) {
                            try fileHandle.write(contentsOf: dataToWrite)
                        } else {
                            fileHandle.write(dataToWrite)
                        }
                    }
                    
                    let progress = Float(audioFile.framePosition) / Float(totalLength)
                    progressHandler?(progress)
                }
                
                var flushBuffer = [UInt8](repeating: 0, count: 7200)
                let flushedBytes = flushBuffer.withUnsafeMutableBufferPointer { flushPtr -> Int32 in
                    return lame_encode_flush(lame, flushPtr.baseAddress, 7200)
                }
                
                if flushedBytes > 0 {
                    let dataToWrite = Data(bytes: flushBuffer, count: Int(flushedBytes))
                    if #available(iOS 13.4, *) {
                        try fileHandle.write(contentsOf: dataToWrite)
                    } else {
                        fileHandle.write(dataToWrite)
                    }
                }
            } else {
                // Fallback / Unsupported format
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