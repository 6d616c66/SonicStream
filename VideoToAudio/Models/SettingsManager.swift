//
//  SettingsManager.swift
//  VideoToAudio
//
//  全局设置管理器 - UserDefaults 持久化
//

import Foundation

enum AudioFormat: String, CaseIterable {
    case mp3 = "MP3"
    case aac = "AAC"
    case wav = "WAV"
}

enum AudioQuality: String, CaseIterable {
    case low = "128kbps"
    case medium = "192kbps"
    case high = "256kbps"
    case ultra = "320kbps"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .ultra: return "High Fidelity"
        }
    }
    
    var bitrate: Int {
        switch self {
        case .low: return 128000
        case .medium: return 192000
        case .high: return 256000
        case .ultra: return 320000
        }
    }
}

enum SampleRate: String, CaseIterable {
    case rate22050 = "22050 Hz"
    case rate44100 = "44100 Hz"
    case rate48000 = "48000 Hz"
    
    var displayName: String {
        switch self {
        case .rate22050: return "Voice Quality"
        case .rate44100: return "CD Standard"
        case .rate48000: return "Studio Standard"
        }
    }
    
    var value: Double {
        switch self {
        case .rate22050: return 22050
        case .rate44100: return 44100
        case .rate48000: return 48000
        }
    }
}

class SettingsManager {
    static let shared = SettingsManager()
    
    private let defaults = UserDefaults.standard
    
    // MARK: - Keys
    private enum Keys {
        static let defaultFormat = "settings_default_format"
        static let audioQuality = "settings_audio_quality"
        static let sampleRate = "settings_sample_rate"
        static let autoDownload = "settings_auto_download"
        static let removeSourceFile = "settings_remove_source_file"
    }
    
    // MARK: - Properties
    
    var defaultFormat: AudioFormat {
        get {
            guard let raw = defaults.string(forKey: Keys.defaultFormat),
                  let format = AudioFormat(rawValue: raw) else {
                return .mp3
            }
            return format
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.defaultFormat)
        }
    }
    
    var audioQuality: AudioQuality {
        get {
            guard let raw = defaults.string(forKey: Keys.audioQuality),
                  let quality = AudioQuality(rawValue: raw) else {
                return .ultra
            }
            return quality
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.audioQuality)
        }
    }
    
    var sampleRate: SampleRate {
        get {
            guard let raw = defaults.string(forKey: Keys.sampleRate),
                  let rate = SampleRate(rawValue: raw) else {
                return .rate48000
            }
            return rate
        }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.sampleRate)
        }
    }
    
    var autoDownload: Bool {
        get { return defaults.bool(forKey: Keys.autoDownload) }
        set { defaults.set(newValue, forKey: Keys.autoDownload) }
    }
    
    var removeSourceFile: Bool {
        get { return defaults.bool(forKey: Keys.removeSourceFile) }
        set { defaults.set(newValue, forKey: Keys.removeSourceFile) }
    }
    
    // MARK: - Initialization
    
    private init() {
        registerDefaults()
    }
    
    private func registerDefaults() {
        defaults.register(defaults: [
            Keys.defaultFormat: AudioFormat.mp3.rawValue,
            Keys.audioQuality: AudioQuality.ultra.rawValue,
            Keys.sampleRate: SampleRate.rate48000.rawValue,
            Keys.autoDownload: true,
            Keys.removeSourceFile: false
        ])
    }
    
    // MARK: - Cache Management
    
    func getCacheSize() -> Int64 {
        let tmpDir = FileManager.default.temporaryDirectory
        return directorySize(url: tmpDir)
    }
    
    func clearCache() {
        let tmpDir = FileManager.default.temporaryDirectory
        do {
            let files = try FileManager.default.contentsOfDirectory(at: tmpDir, includingPropertiesForKeys: nil)
            for file in files {
                try? FileManager.default.removeItem(at: file)
            }
            print("✅ Cache cleared")
        } catch {
            print("❌ Failed to clear cache: \(error)")
        }
    }
    
    func formattedCacheSize() -> String {
        let bytes = getCacheSize()
        let mb = Double(bytes) / (1024 * 1024)
        if mb < 1 {
            let kb = Double(bytes) / 1024
            return String(format: "%.1f KB", kb)
        }
        return String(format: "%.1f MB", mb)
    }
    
    private func directorySize(url: URL) -> Int64 {
        var size: Int64 = 0
        let resourceKeys: [URLResourceKey] = [.fileSizeKey, .isDirectoryKey]
        
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: resourceKeys) else {
            return 0
        }
        
        for case let fileURL as URL in enumerator {
            do {
                let values = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                if values.isDirectory != true {
                    size += Int64(values.fileSize ?? 0)
                }
            } catch { }
        }
        
        return size
    }
}
