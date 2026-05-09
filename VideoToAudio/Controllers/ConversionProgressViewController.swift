//
//  ConversionProgressViewController.swift
//  VideoToAudio
//
//  转换进度页面 - 显示实时转换进度、暂停/取消
//

import UIKit
import AVFoundation
import SnapKit

class ConversionProgressViewController: UIViewController {
    
    // MARK: - Properties
    private var inputURL: URL
    private var exportSession: AVAssetExportSession?
    private var progressTimer: Timer?
    private var isPaused = false
    private var selectedFormat: AudioOutputFormat = .m4a
    
    var onConversionComplete: ((URL, String, Double, Double) -> Void)?
    var onConversionCancelled: (() -> Void)?
    
    // MARK: - UI
    private let statusDot: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.primary
        v.layer.cornerRadius = 5
        return v
    }()
    private let statusLabel: UILabel = {
        let l = UILabel()
        l.text = "progress.status".localized
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let headlineLabel: UILabel = {
        let l = UILabel()
        l.text = "progress.extracting".localized
        l.font = .systemFont(ofSize: 34, weight: .bold)
        l.textColor = AppColors.textPrimary
        return l
    }()
    
    // File info card
    private let fileCard: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    private let fileIconBg: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainerHigh
        v.layer.cornerRadius = 12
        return v
    }()
    private let fileIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "film.fill"))
        iv.tintColor = AppColors.primary
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    private let fileNameLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.textColor = AppColors.textPrimary
        l.numberOfLines = 1
        l.lineBreakMode = .byTruncatingMiddle
        return l
    }()
    private let fileSizeLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        l.textColor = AppColors.textSecondary
        return l
    }()
    
    // Output format
    private let outputLabel: UILabel = {
        let l = UILabel()
        l.text = "conversion.targetFormat".localized
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let formatChip: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.primary.withAlphaComponent(0.2)
        v.layer.cornerRadius = 6
        return v
    }()
    private let formatLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .bold)
        l.textColor = AppColors.primary
        return l
    }()
    private let bitrateLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        l.textColor = AppColors.textSecondary
        return l
    }()
    
    // Progress
    private let percentLabel: UILabel = {
        let l = UILabel()
        l.text = "0%"
        l.font = .systemFont(ofSize: 48, weight: .bold)
        l.textColor = AppColors.primary
        l.textAlignment = .right
        return l
    }()
    private let progressBar = CustomProgressView()
    private let frameLabel: UILabel = {
        let l = UILabel()
        l.text = "progress.processing".localized
        l.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let remainingLabel: UILabel = {
        let l = UILabel()
        l.text = ""
        l.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        l.textColor = AppColors.textSecondary
        l.textAlignment = .right
        return l
    }()
    
    // Buttons
    private let pauseButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = AppColors.surfaceContainerHigh
        btn.layer.cornerRadius = 16
        btn.layer.borderWidth = 0.5
        btn.layer.borderColor = AppColors.borderMedium.cgColor
        return btn
    }()
    private let cancelButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor(hex: "#93000a", alpha: 0.3)
        btn.layer.cornerRadius = 16
        btn.layer.borderWidth = 0.5
        btn.layer.borderColor = AppColors.error.withAlphaComponent(0.3).cgColor
        return btn
    }()
    
    private var startTime: Date?
    
    // MARK: - Init
    init(inputURL: URL) {
        self.inputURL = inputURL
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.surface
        navigationItem.hidesBackButton = true
        setupUI()
        startConversion()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        progressTimer?.invalidate()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        let scrollView = UIScrollView()
        let contentView = UIView()
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        contentView.snp.makeConstraints { $0.edges.width.equalToSuperview() }
        
        // Status row
        let statusStack = UIStackView(arrangedSubviews: [statusDot, statusLabel])
        statusStack.spacing = 8
        statusStack.alignment = .center
        statusDot.snp.makeConstraints { $0.size.equalTo(10) }
        
        contentView.addSubview(statusStack)
        contentView.addSubview(headlineLabel)
        statusStack.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.equalToSuperview().offset(20)
        }
        headlineLabel.snp.makeConstraints {
            $0.top.equalTo(statusStack.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(20)
        }
        
        // Pulse animation on status dot
        animateStatusDot()
        
        // File card
        contentView.addSubview(fileCard)
        fileCard.snp.makeConstraints {
            $0.top.equalTo(headlineLabel.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        fileCard.addSubview(fileIconBg)
        fileIconBg.addSubview(fileIcon)
        fileCard.addSubview(fileNameLabel)
        fileCard.addSubview(fileSizeLabel)
        fileCard.addSubview(outputLabel)
        fileCard.addSubview(formatChip)
        formatChip.addSubview(formatLabel)
        fileCard.addSubview(bitrateLabel)
        fileCard.addSubview(percentLabel)
        fileCard.addSubview(progressBar)
        fileCard.addSubview(frameLabel)
        fileCard.addSubview(remainingLabel)
        
        fileIconBg.snp.makeConstraints {
            $0.top.leading.equalToSuperview().offset(16)
            $0.size.equalTo(56)
        }
        fileIcon.snp.makeConstraints { $0.center.equalToSuperview(); $0.size.equalTo(24) }
        fileNameLabel.snp.makeConstraints {
            $0.leading.equalTo(fileIconBg.snp.trailing).offset(12)
            $0.top.equalTo(fileIconBg).offset(4)
            $0.trailing.equalToSuperview().offset(-16)
        }
        fileSizeLabel.snp.makeConstraints {
            $0.leading.equalTo(fileNameLabel)
            $0.top.equalTo(fileNameLabel.snp.bottom).offset(4)
        }
        
        outputLabel.snp.makeConstraints {
            $0.top.equalTo(fileIconBg.snp.bottom).offset(20)
            $0.leading.equalToSuperview().offset(16)
        }
        formatChip.snp.makeConstraints {
            $0.top.equalTo(outputLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
            $0.height.equalTo(28)
        }
        formatLabel.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12))
        }
        bitrateLabel.snp.makeConstraints {
            $0.leading.equalTo(formatChip.snp.trailing).offset(8)
            $0.centerY.equalTo(formatChip)
        }
        percentLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalTo(formatChip)
        }
        progressBar.snp.makeConstraints {
            $0.top.equalTo(formatChip.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        frameLabel.snp.makeConstraints {
            $0.top.equalTo(progressBar.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
            $0.bottom.equalToSuperview().offset(-16)
        }
        remainingLabel.snp.makeConstraints {
            $0.top.equalTo(progressBar.snp.bottom).offset(8)
            $0.trailing.equalToSuperview().offset(-16)
        }
        
        // Set file info
        fileNameLabel.text = inputURL.lastPathComponent
        let asset = AVAsset(url: inputURL)
        let duration = asset.duration.seconds
        let fileAttrs = try? FileManager.default.attributesOfItem(atPath: inputURL.path)
        let size = (fileAttrs?[.size] as? NSNumber)?.doubleValue ?? 0
        fileSizeLabel.text = String(format: "%.1f MB • %02d:%02d", size / (1024*1024), Int(duration)/60, Int(duration)%60)
        
        let settings = SettingsManager.shared
        formatLabel.text = settings.defaultFormat.rawValue
        bitrateLabel.text = "→ \(settings.audioQuality.rawValue)"
        
        // Buttons
        let btnStack = UIStackView(arrangedSubviews: [pauseButton, cancelButton])
        btnStack.axis = .horizontal
        btnStack.spacing = 12
        btnStack.distribution = .fillEqually
        contentView.addSubview(btnStack)
        btnStack.snp.makeConstraints {
            $0.top.equalTo(fileCard.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.height.equalTo(56)
            $0.bottom.equalToSuperview().offset(-40)
        }
        
        setupButton(pauseButton, icon: "pause.fill", title: "progress.pause".localized)
        setupButton(cancelButton, icon: "xmark", title: "progress.cancel".localized)
        
        pauseButton.addTarget(self, action: #selector(pauseTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
    }
    
    private func setupButton(_ btn: UIButton, icon: String, title: String) {
        let iconIV = UIImageView(image: UIImage(systemName: icon))
        iconIV.tintColor = btn == cancelButton ? AppColors.error : AppColors.textPrimary
        let label = UILabel()
        label.text = title
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textColor = btn == cancelButton ? AppColors.error : AppColors.textPrimary
        let stack = UIStackView(arrangedSubviews: [iconIV, label])
        stack.spacing = 8
        stack.alignment = .center
        stack.isUserInteractionEnabled = false
        btn.addSubview(stack)
        stack.snp.makeConstraints { $0.center.equalToSuperview() }
        iconIV.snp.makeConstraints { $0.size.equalTo(18) }
    }
    
    private func animateStatusDot() {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.repeat, .autoreverse]) {
            self.statusDot.alpha = 0.3
        }
    }
    
    // MARK: - Conversion
    private func startConversion() {
        startTime = Date()
        let asset = AVAsset(url: inputURL)

        guard let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            showError("converter.failed".localized)
            return
        }

        let outputName = "output_\(UUID().uuidString).\(selectedFormat.fileExtension)"
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(outputName)

        session.outputURL = outputURL
        session.outputFileType = selectedFormat.outputFileType
        self.exportSession = session

        formatLabel.text = selectedFormat.displayName
        bitrateLabel.text = "→ \(SettingsManager.shared.audioQuality.rawValue)"

        session.exportAsynchronously { [weak self] in
            DispatchQueue.main.async {
                self?.progressTimer?.invalidate()
                switch session.status {
                case .completed:
                    self?.handleCompletion(outputURL: outputURL)
                case .failed:
                    self?.showError(session.error?.localizedDescription ?? "common.exportFailed".localized)
                case .cancelled:
                    self?.onConversionCancelled?()
                    self?.navigationController?.popViewController(animated: true)
                default: break
                }
            }
        }

        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateProgress()
        }
    }

    func setOutputFormat(_ format: AudioOutputFormat) {
        self.selectedFormat = format
    }
    
    private func updateProgress() {
        guard let session = exportSession else { return }
        let progress = session.progress
        percentLabel.text = "\(Int(progress * 100))%"
        progressBar.progress = progress
        
        if progress > 0, let start = startTime {
            let elapsed = Date().timeIntervalSince(start)
            let totalEstimate = elapsed / Double(progress)
            let remaining = Int(totalEstimate - elapsed)
            remainingLabel.text = "~\(remaining)s \("progress.remaining".localized)"
        }
        frameLabel.text = "progress.processing".localized
    }
    
    private func handleCompletion(outputURL: URL) {
        let fileAttrs = try? FileManager.default.attributesOfItem(atPath: outputURL.path)
        let fileSize = (fileAttrs?[.size] as? NSNumber)?.doubleValue ?? 0
        let asset = AVAsset(url: inputURL)
        let duration = asset.duration.seconds
        let resolution = getVideoResolution(url: inputURL)

        let settings = SettingsManager.shared

        // ALWAYS save audio to sandbox Documents/AudioLibrary/
        let finalFileURL = saveToLibrary(outputURL)

        CoreDataManager.shared.saveRecord(
            fileName: inputURL.lastPathComponent,
            fileURL: finalFileURL.path,
            videoURL: inputURL.path,
            size: fileSize,
            duration: duration,
            resolution: resolution
        )

        // Remove source file if enabled
        if settings.removeSourceFile {
            try? FileManager.default.removeItem(at: inputURL)
        }

        onConversionComplete?(finalFileURL, inputURL.lastPathComponent, fileSize, duration)

        // 跳转到 ConversionViewController 并关闭当前页面
        let conversionVC = ConversionViewController(
            audioURL: finalFileURL,
            fileName: inputURL.lastPathComponent,
            fileSize: fileSize,
            duration: duration
        )

        // 获取当前 navigationController 的 viewControllers
        var viewControllers = navigationController?.viewControllers ?? []
        // 移除 ConversionProgressViewController
        viewControllers.removeLast()
        // 添加 ConversionViewController
        viewControllers.append(conversionVC)
        // 设置新的栈并推送
        navigationController?.setViewControllers(viewControllers, animated: true)
    }

    private func saveToLibrary(_ url: URL) -> URL {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let libraryFolder = documentsURL.appendingPathComponent("AudioLibrary", isDirectory: true)

        // Create AudioLibrary folder if it doesn't exist
        try? FileManager.default.createDirectory(at: libraryFolder, withIntermediateDirectories: true)

        let fileName = url.lastPathComponent
        let destinationURL = libraryFolder.appendingPathComponent(fileName)

        // Copy file to library
        try? FileManager.default.copyItem(at: url, to: destinationURL)

        return destinationURL
    }
    
    private func getVideoResolution(url: URL) -> String {
        let asset = AVAsset(url: url)
        guard let track = asset.tracks(withMediaType: .video).first else { return "未知" }
        let height = Int(track.naturalSize.height)
        switch height {
        case 2160...: return "4K"
        case 1080..<2160: return "1080P"
        case 720..<1080: return "720P"
        default: return "\(height)P"
        }
    }
    
    private func showError(_ msg: String) {
        let alert = UIAlertController(title: "converter.failed".localized, message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.ok".localized, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    // MARK: - Actions
    @objc private func pauseTapped() {
        // AVAssetExportSession doesn't support pause, show info
        let alert = UIAlertController(title: "common.ok".localized, message: "progress.pause".localized, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.ok".localized, style: .default))
        present(alert, animated: true)
    }

    @objc private func cancelTapped() {
        let alert = UIAlertController(title: "progress.cancelConversion".localized, message: "progress.cancelConfirm".localized, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "progress.cancelConversion".localized, style: .destructive) { [weak self] _ in
            self?.exportSession?.cancelExport()
            self?.onConversionCancelled?()
            self?.navigationController?.popViewController(animated: true)
        })
        alert.addAction(UIAlertAction(title: "progress.continue".localized, style: .cancel))
        present(alert, animated: true)
    }
}
