//
//  LocalizationManager.swift
//  VideoToAudio
//
//  多语言管理 - 支持中文和英文
//

import UIKit

class LocalizationManager {
    static let shared = LocalizationManager()

    enum Language: String, CaseIterable {
        case chinese = "zh-Hans"
        case english = "en"

        var displayName: String {
            switch self {
            case .chinese: return "中文"
            case .english: return "English"
            }
        }
    }

    private let kCurrentLanguage = "kCurrentLanguage"

    var currentLanguage: Language {
        get {
            guard let raw = UserDefaults.standard.string(forKey: kCurrentLanguage),
                  let lang = Language(rawValue: raw) else {
                return .chinese // 默认中文
            }
            return lang
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: kCurrentLanguage)
            NotificationCenter.default.post(name: .languageChanged, object: nil)
        }
    }

    private init() {}

    func localized(_ key: String) -> String {
        let bundle = Bundle.main
        if let path = bundle.path(forResource: currentLanguage.rawValue, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle.localizedString(forKey: key, value: nil, table: nil)
        }
        // Fallback
        return NSLocalizedString(key, comment: "")
    }
}

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}

// MARK: - String Extension for Localization

extension String {
    var localized: String {
        return LocalizationManager.shared.localized(self)
    }
}
