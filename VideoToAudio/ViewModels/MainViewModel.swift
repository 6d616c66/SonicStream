import Foundation
import AVFoundation

enum ConversionState {
    case idle
    case converting
    case success(URL, fileName: String, fileSize: Double, duration: Double)
    case failure(String)
}

class MainViewModel {
    private let processor: VideoProcessorProtocol
    
    var onStateChange: ((ConversionState) -> Void)?
    
    var state: ConversionState = .idle {
        didSet {
            onStateChange?(state)
        }
    }
    
    init(processor: VideoProcessorProtocol = VideoProcessor()) {
        self.processor = processor
    }
    
    func getTodayStats() -> String {
        let records = CoreDataManager.shared.fetchRecentRecords()
        let today = Calendar.current.startOfDay(for: Date())
        let count = records.filter { ($0.importDate ?? Date.distantPast) >= today }.count
        return "\(count)"
    }
    
    func getRecentRecords() -> [VideoRecord] {
        return CoreDataManager.shared.fetchRecentRecords()
    }
    
    func getTotalStorageStats() -> String {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!

        // Videos folder
        let videosFolder = documentsURL.appendingPathComponent("Videos", isDirectory: true)
        let videosSize = getFolderSize(url: videosFolder)

        // AudioLibrary folder
        let audioFolder = documentsURL.appendingPathComponent("AudioLibrary", isDirectory: true)
        let audioSize = getFolderSize(url: audioFolder)

        let totalBytes = videosSize + audioSize
        let gbs = totalBytes / (1024 * 1024 * 1024)
        return String(format: "%.1f", gbs)
    }

    private func getFolderSize(url: URL) -> Double {
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) else {
            return 0
        }

        var totalSize: Double = 0
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                totalSize += Double(resourceValues.fileSize ?? 0)
            } catch {
                continue
            }
        }
        return totalSize
    }
    
    func processVideo(inputURL: URL) {
        state = .converting
        
        let fileName = "output_\(UUID().uuidString).m4a"
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        processor.convertVideoToAudio(inputURL: inputURL, outputURL: outputURL) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let url):
                    // 获取实际文件信息
                    let fileSize = self?.getFileSize(url: url) ?? 0
                    let duration = self?.getVideoDuration(url: inputURL) ?? 0
                    let resolution = self?.getVideoResolution(url: inputURL) ?? "未知"
                    
                    // 保存记录（包含原始视频URL）
                    CoreDataManager.shared.saveRecord(
                        fileName: inputURL.lastPathComponent,
                        fileURL: url.path,
                        videoURL: inputURL.path, // 保存原始视频路径
                        size: fileSize,
                        duration: duration,
                        resolution: resolution
                    )
                    
                    // 返回完整信息
                    self?.state = .success(url, 
                                          fileName: inputURL.lastPathComponent, 
                                          fileSize: fileSize, 
                                          duration: duration)
                case .failure(let error):
                    self?.state = .failure(error.localizedDescription)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getFileSize(url: URL) -> Double {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? NSNumber {
                return fileSize.doubleValue
            }
        } catch {
            print("❌ Failed to get file size: \(error)")
        }
        return 0
    }
    
    private func getVideoDuration(url: URL) -> Double {
        let asset = AVAsset(url: url)
        return asset.duration.seconds
    }
    
    private func getVideoResolution(url: URL) -> String {
        let asset = AVAsset(url: url)
        guard let track = asset.tracks(withMediaType: .video).first else {
            return "未知"
        }
        let size = track.naturalSize
        let height = Int(size.height)
        
        switch height {
        case 2160...:
            return "4K"
        case 1440..<2160:
            return "2K"
        case 1080..<1440:
            return "1080P"
        case 720..<1080:
            return "720P"
        case 480..<720:
            return "480P"
        default:
            return "\(height)P"
        }
    }
}
