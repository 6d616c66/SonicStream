import UIKit
import SnapKit

class SettingsViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    // MARK: - Language Section
    private let sectionTitleLanguage = SettingsViewController.makeSectionTitle("settings.language".localized)
    private let languageCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    private let languageIcon = SettingsViewController.makeIcon("globe", color: AppColors.primary)
    private let languageTitleLabel = SettingsViewController.makeLabel("settings.language".localized, size: 17, weight: .semibold)
    private let languageSegment: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["中文", "English"])
        sc.selectedSegmentTintColor = AppColors.primary
        sc.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14, weight: .semibold)], for: .selected)
        sc.setTitleTextAttributes([.foregroundColor: AppColors.textSecondary, .font: UIFont.systemFont(ofSize: 14, weight: .medium)], for: .normal)
        sc.backgroundColor = AppColors.surfaceContainerHigh
        return sc
    }()

    // MARK: - Conversion Preferences
    private let sectionTitleConversion = SettingsViewController.makeSectionTitle("settings.conversionPrefs".localized)
    private let formatCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    private let formatIcon = SettingsViewController.makeIcon("mic.fill", color: AppColors.primary)
    private let formatTitleLabel = SettingsViewController.makeLabel("settings.defaultFormat".localized, size: 17, weight: .semibold)
    private let formatSegment: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["MP3", "AAC", "WAV"])
        sc.selectedSegmentTintColor = AppColors.primary
        sc.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14, weight: .semibold)], for: .selected)
        sc.setTitleTextAttributes([.foregroundColor: AppColors.textSecondary, .font: UIFont.systemFont(ofSize: 14, weight: .medium)], for: .normal)
        sc.backgroundColor = AppColors.surfaceContainerHigh
        return sc
    }()

    // Audio Quality + Sample Rate
    private let qualityCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    private let qualityTitleLabel = SettingsViewController.makeCapsLabel("settings.audioQuality".localized)
    private let qualityValueLabel = SettingsViewController.makeLabel("320kbps", size: 28, weight: .bold)
    private let qualitySubLabel: UILabel = {
        let l = SettingsViewController.makeLabel("High Fidelity", size: 13, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let qualityChevron = SettingsViewController.makeIcon("chevron.down", color: AppColors.textSecondary, size: 12)

    private let sampleCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    private let sampleTitleLabel = SettingsViewController.makeCapsLabel("settings.sampleRate".localized)
    private let sampleValueLabel = SettingsViewController.makeLabel("48kHz", size: 28, weight: .bold)
    private let sampleSubLabel: UILabel = {
        let l = SettingsViewController.makeLabel("Studio Standard", size: 13, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let sampleAdjustIcon = SettingsViewController.makeIcon("slider.horizontal.3", color: AppColors.textSecondary, size: 16)

    // MARK: - About
    private let sectionTitleAbout = SettingsViewController.makeSectionTitle("settings.about".localized)
    private let aboutCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()

    // Clear Cache
    private let clearCacheButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = AppColors.surfaceContainer
        btn.layer.cornerRadius = 16
        btn.layer.borderWidth = 1
        btn.layer.borderColor = AppColors.error.withAlphaComponent(0.3).cgColor
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.surface
        title = "settings.title".localized
        setupScrollView()
        setupLanguageSection()
        setupFormatSection()
        setupQualitySection()
        setupAboutSection()
        setupClearCache()
        loadSettings()
        setupNotifications()
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleLanguageChange), name: .languageChanged, object: nil)
    }

    @objc private func handleLanguageChange() {
        // Refresh UI with new language
        title = "settings.title".localized
        sectionTitleLanguage.text = "settings.language".localized.uppercased()
        languageTitleLabel.text = "settings.language".localized
        sectionTitleConversion.text = "settings.conversionPrefs".localized.uppercased()
        formatTitleLabel.text = "settings.defaultFormat".localized
        qualityTitleLabel.text = "settings.audioQuality".localized
        sampleTitleLabel.text = "settings.sampleRate".localized
        sectionTitleAbout.text = "settings.about".localized.uppercased()

        // Update about rows
        updateAboutRows()

        // Update clear cache button
        for subview in clearCacheButton.subviews {
            if let label = subview as? UILabel {
                label.text = "settings.clearCache".localized
                return
            }
        }
    }

    private func updateAboutRows() {
        // Remove old rows from aboutCard
        aboutCard.subviews.forEach { $0.removeFromSuperview() }

        let rows: [(String, String?, Bool, Int)] = [
            ("settings.privacy".localized, nil, true, 0),
            ("settings.terms".localized, nil, true, 1),
            ("settings.version".localized, "2.4.0 (Build 88)", false, -1)
        ]

        var prev: UIView?
        for (i, row) in rows.enumerated() {
            let container = UIView()
            let titleL = SettingsViewController.makeLabel(row.0, size: 17, weight: .regular)
            container.addSubview(titleL)
            titleL.snp.makeConstraints {
                $0.leading.equalToSuperview().offset(16)
                $0.centerY.equalToSuperview()
            }

            if row.2 {
                let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
                arrow.tintColor = AppColors.textSecondary
                container.addSubview(arrow)
                arrow.snp.makeConstraints {
                    $0.trailing.equalToSuperview().offset(-16)
                    $0.centerY.equalToSuperview()
                    $0.size.equalTo(14)
                }

                // Add tap gesture for privacy and terms
                if row.3 >= 0 {
                    container.tag = row.3
                    let tap = UITapGestureRecognizer(target: self, action: #selector(aboutRowTapped(_:)))
                    container.addGestureRecognizer(tap)
                    container.isUserInteractionEnabled = true
                }
            } else if let val = row.1 {
                let valL = SettingsViewController.makeLabel(val, size: 15, weight: .regular)
                valL.textColor = AppColors.textSecondary
                container.addSubview(valL)
                valL.snp.makeConstraints {
                    $0.trailing.equalToSuperview().offset(-16)
                    $0.centerY.equalToSuperview()
                }
            }

            aboutCard.addSubview(container)
            container.snp.makeConstraints {
                if let p = prev { $0.top.equalTo(p.snp.bottom) }
                else { $0.top.equalToSuperview() }
                $0.leading.trailing.equalToSuperview()
                $0.height.equalTo(52)
                if i == rows.count - 1 { $0.bottom.equalToSuperview() }
            }

            if i < rows.count - 1 {
                let s = UIView()
                s.backgroundColor = AppColors.borderSubtle
                aboutCard.addSubview(s)
                s.snp.makeConstraints {
                    $0.bottom.equalTo(container)
                    $0.leading.trailing.equalToSuperview().inset(16)
                    $0.height.equalTo(0.5)
                }
            }
            prev = container
        }
    }

    @objc private func aboutRowTapped(_ gesture: UITapGestureRecognizer) {
        guard let tag = gesture.view?.tag else { return }

        switch tag {
        case 0:
            // Privacy Policy
            let vc = PrivacyPolicyViewController()
            navigationController?.pushViewController(vc, animated: true)
        case 1:
            // Terms of Service
            let vc = TermsOfServiceViewController()
            navigationController?.pushViewController(vc, animated: true)
        default:
            break
        }
    }

    // MARK: - Setup

    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        scrollView.contentInsetAdjustmentBehavior = .always
        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalToSuperview()
        }
    }

    private func setupLanguageSection() {
        contentView.addSubview(sectionTitleLanguage)
        sectionTitleLanguage.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.equalToSuperview().offset(20)
        }

        contentView.addSubview(languageCard)
        languageCard.addSubview(languageIcon)
        languageCard.addSubview(languageTitleLabel)
        languageCard.addSubview(languageSegment)

        languageCard.snp.makeConstraints {
            $0.top.equalTo(sectionTitleLanguage.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        languageIcon.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.top.equalToSuperview().offset(20)
            $0.size.equalTo(24)
        }
        languageTitleLabel.snp.makeConstraints {
            $0.leading.equalTo(languageIcon.snp.trailing).offset(12)
            $0.centerY.equalTo(languageIcon)
        }
        languageSegment.snp.makeConstraints {
            $0.top.equalTo(languageIcon.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(36)
            $0.bottom.equalToSuperview().offset(-20)
        }
        languageSegment.addTarget(self, action: #selector(languageChanged(_:)), for: .valueChanged)
    }

    private func setupFormatSection() {
        contentView.addSubview(sectionTitleConversion)
        sectionTitleConversion.snp.makeConstraints {
            $0.top.equalTo(languageCard.snp.bottom).offset(24)
            $0.leading.equalToSuperview().offset(20)
        }

        contentView.addSubview(formatCard)
        formatCard.addSubview(formatIcon)
        formatCard.addSubview(formatTitleLabel)
        formatCard.addSubview(formatSegment)

        formatCard.snp.makeConstraints {
            $0.top.equalTo(sectionTitleConversion.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        formatIcon.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.top.equalToSuperview().offset(20)
            $0.size.equalTo(24)
        }
        formatTitleLabel.snp.makeConstraints {
            $0.leading.equalTo(formatIcon.snp.trailing).offset(12)
            $0.centerY.equalTo(formatIcon)
        }
        formatSegment.snp.makeConstraints {
            $0.top.equalTo(formatIcon.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(36)
            $0.bottom.equalToSuperview().offset(-20)
        }
        formatSegment.addTarget(self, action: #selector(formatChanged), for: .valueChanged)
    }

    private func setupQualitySection() {
        let hStack = UIStackView()
        hStack.axis = .horizontal
        hStack.spacing = 12
        hStack.distribution = .fillEqually
        contentView.addSubview(hStack)
        hStack.snp.makeConstraints {
            $0.top.equalTo(formatCard.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        // Quality card
        qualityCard.addSubview(qualityTitleLabel)
        qualityCard.addSubview(qualityValueLabel)
        qualityCard.addSubview(qualitySubLabel)
        qualityCard.addSubview(qualityChevron)
        qualityTitleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().offset(16) }
        qualityValueLabel.snp.makeConstraints {
            $0.top.equalTo(qualityTitleLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
        }
        qualitySubLabel.snp.makeConstraints {
            $0.top.equalTo(qualityValueLabel.snp.bottom).offset(4)
            $0.leading.equalToSuperview().offset(16)
            $0.bottom.equalToSuperview().offset(-16)
        }
        qualityChevron.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalTo(qualitySubLabel)
        }
        let qualityTap = UITapGestureRecognizer(target: self, action: #selector(qualityTapped))
        qualityCard.addGestureRecognizer(qualityTap)

        // Sample card
        sampleCard.addSubview(sampleTitleLabel)
        sampleCard.addSubview(sampleValueLabel)
        sampleCard.addSubview(sampleSubLabel)
        sampleCard.addSubview(sampleAdjustIcon)
        sampleTitleLabel.snp.makeConstraints { $0.top.leading.equalToSuperview().offset(16) }
        sampleValueLabel.snp.makeConstraints {
            $0.top.equalTo(sampleTitleLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
        }
        sampleSubLabel.snp.makeConstraints {
            $0.top.equalTo(sampleValueLabel.snp.bottom).offset(4)
            $0.leading.equalToSuperview().offset(16)
            $0.bottom.equalToSuperview().offset(-16)
        }
        sampleAdjustIcon.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalTo(sampleSubLabel)
        }
        let sampleTap = UITapGestureRecognizer(target: self, action: #selector(sampleTapped))
        sampleCard.addGestureRecognizer(sampleTap)

        hStack.addArrangedSubview(qualityCard)
        hStack.addArrangedSubview(sampleCard)
    }

    private func setupAboutSection() {
        contentView.addSubview(sectionTitleAbout)
        sectionTitleAbout.snp.makeConstraints {
            $0.top.equalTo(qualityCard.snp.bottom).offset(24)
            $0.leading.equalToSuperview().offset(20)
        }

        contentView.addSubview(aboutCard)
        aboutCard.snp.makeConstraints {
            $0.top.equalTo(sectionTitleAbout.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        updateAboutRows()
    }

    private func setupClearCache() {
        let cacheLabel = SettingsViewController.makeLabel("settings.clearCache".localized, size: 17, weight: .semibold)
        cacheLabel.textColor = AppColors.error
        cacheLabel.textAlignment = .center
        clearCacheButton.addSubview(cacheLabel)
        cacheLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }

        contentView.addSubview(clearCacheButton)
        clearCacheButton.snp.makeConstraints {
            $0.top.equalTo(aboutCard.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(52)
            $0.bottom.equalToSuperview().offset(-40)
        }
        clearCacheButton.addTarget(self, action: #selector(clearCacheTapped), for: .touchUpInside)
    }

    // MARK: - Load/Save

    private func loadSettings() {
        // Load language
        switch LocalizationManager.shared.currentLanguage {
        case .chinese:
            languageSegment.selectedSegmentIndex = 0
        case .english:
            languageSegment.selectedSegmentIndex = 1
        }

        // Load format
        let settings = SettingsManager.shared
        switch settings.defaultFormat {
        case .mp3: formatSegment.selectedSegmentIndex = 0
        case .aac: formatSegment.selectedSegmentIndex = 1
        case .wav: formatSegment.selectedSegmentIndex = 2
        }
        qualityValueLabel.text = settings.audioQuality.rawValue
        qualitySubLabel.text = settings.audioQuality.displayName

        let rateKHz = Int(settings.sampleRate.value / 1000)
        sampleValueLabel.text = "\(rateKHz)kHz"
        sampleSubLabel.text = settings.sampleRate.displayName
    }

    // MARK: - Actions

    @objc private func languageChanged(_ sender: UISegmentedControl) {
        let language: LocalizationManager.Language = sender.selectedSegmentIndex == 0 ? .chinese : .english
        LocalizationManager.shared.currentLanguage = language
    }

    @objc private func formatChanged() {
        let formats: [AudioFormat] = [.mp3, .aac, .wav]
        SettingsManager.shared.defaultFormat = formats[formatSegment.selectedSegmentIndex]
    }

    @objc private func qualityTapped() {
        let alert = UIAlertController(title: "settings.audioQuality".localized, message: nil, preferredStyle: .actionSheet)
        for q in AudioQuality.allCases {
            alert.addAction(UIAlertAction(title: "\(q.rawValue) (\(q.displayName))", style: .default) { [weak self] _ in
                SettingsManager.shared.audioQuality = q
                self?.qualityValueLabel.text = q.rawValue
                self?.qualitySubLabel.text = q.displayName
            })
        }
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    @objc private func sampleTapped() {
        let alert = UIAlertController(title: "settings.sampleRate".localized, message: nil, preferredStyle: .actionSheet)
        for s in SampleRate.allCases {
            alert.addAction(UIAlertAction(title: "\(s.rawValue) (\(s.displayName))", style: .default) { [weak self] _ in
                SettingsManager.shared.sampleRate = s
                let kHz = Int(s.value / 1000)
                self?.sampleValueLabel.text = "\(kHz)kHz"
                self?.sampleSubLabel.text = s.displayName
            })
        }
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    @objc private func clearCacheTapped() {
        let size = SettingsManager.shared.formattedCacheSize()
        let alert = UIAlertController(title: "settings.clearCache".localized, message: "\("settings.cacheSize".localized): \(size)", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.delete".localized, style: .destructive) { [weak self] _ in
            // Clear all records from CoreData
            CoreDataManager.shared.clearAllRecords()
            // Clear audio files from sandbox
            self?.clearAudioLibrary()
            // Clear cache
            SettingsManager.shared.clearCache()
        })
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    private func clearAudioLibrary() {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let audioLibrary = documentsURL.appendingPathComponent("AudioLibrary", isDirectory: true)
        try? FileManager.default.removeItem(at: audioLibrary)
    }

    // MARK: - Helpers

    static func makeLabel(_ text: String, size: CGFloat, weight: UIFont.Weight) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: size, weight: weight)
        l.textColor = AppColors.textPrimary
        return l
    }

    static func makeSectionTitle(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = AppColors.primary
        l.text = text.uppercased()
        return l
    }

    static func makeCapsLabel(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = AppColors.textSecondary
        return l
    }

    static func makeIcon(_ name: String, color: UIColor, size: CGFloat = 20) -> UIImageView {
        let iv = UIImageView(image: UIImage(systemName: name))
        iv.tintColor = color
        iv.contentMode = .scaleAspectFit
        return iv
    }
}
