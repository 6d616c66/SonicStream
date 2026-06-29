//
//  ConversionViewController.swift
//  VideoToAudio
//
//  转换进度和音频预览页面
//

import UIKit
import AVFoundation
import SnapKit

class ConversionViewController: UIViewController, AVAudioPlayerDelegate {

    // MARK: - Properties

    private var audioURL: URL
    private var fileName: String
    private var fileSize: Double
    private var duration: Double

    private var audioPlayer: AVAudioPlayer?
    private var progressTimer: Timer?
    private var audioProcessor: AudioProcessor { AudioProcessor.shared }

    // Audio enhancement state
    private var currentGain: Float = 0.0
    private var currentEQPreset: AudioProcessor.EQPreset = .balanced
    private var currentDRCEnabled: Bool = false

    private var targetFormatValueLabel: UILabel?
    private var selectedFormat: AudioOutputFormat = .m4a

    // MARK: - UI Components
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    // 音频可视化区域
    private let visualizationContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.glassCard
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 0.5
        view.layer.borderColor = AppColors.borderSubtle.cgColor
        return view
    }()

    private let backgroundImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.alpha = 0.2
        return iv
    }()

    private let waveformView = WaveformVisualizationView()

    private let centerPlayButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "play.circle")?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 36, weight: .medium)), for: .normal)
        btn.tintColor = AppColors.primary
        return btn
    }()

    private let fileNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = AppColors.textPrimary
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private let metaInfoStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()

    // 进度控制
    private let progressSlider: UISlider = {
        let slider = UISlider()
        slider.minimumTrackTintColor = AppColors.primary
        slider.maximumTrackTintColor = AppColors.surfaceContainerHigh
        slider.setThumbImage(createThumbImage(), for: .normal)
        return slider
    }()

    private let currentTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = AppColors.textSecondary
        label.text = "00:00"
        return label
    }()

    private let remainingTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = AppColors.textSecondary
        label.text = "-00:00"
        label.textAlignment = .right
        return label
    }()

    // 播放控制按钮
    private let rewindButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "gobackward.10"), for: .normal)
        btn.tintColor = AppColors.textPrimary.withAlphaComponent(0.7)
        btn.contentVerticalAlignment = .fill
        btn.contentHorizontalAlignment = .fill
        return btn
    }()

    private let playPauseButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        btn.tintColor = AppColors.primary
        btn.contentVerticalAlignment = .fill
        btn.contentHorizontalAlignment = .fill
        return btn
    }()

    private let forwardButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "goforward.30"), for: .normal)
        btn.tintColor = AppColors.textPrimary.withAlphaComponent(0.7)
        btn.contentVerticalAlignment = .fill
        btn.contentHorizontalAlignment = .fill
        return btn
    }()

    // 音量控制
    private let volumeContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.surfaceContainer
        view.layer.cornerRadius = 12
        return view
    }()

    private let volumeIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "speaker.wave.2.fill"))
        iv.tintColor = AppColors.textSecondary
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let volumeSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0
        slider.maximumValue = 1
        slider.value = 1.0
        slider.minimumTrackTintColor = AppColors.primary
        slider.maximumTrackTintColor = AppColors.surfaceContainerHigh
        return slider
    }()

    // 播放速度控制
    private let speedContainer: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.surfaceContainer
        view.layer.cornerRadius = 12
        return view
    }()

    private let speedIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "speedometer"))
        iv.tintColor = AppColors.textSecondary
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let speedButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("1.0x", for: .normal)
        btn.titleLabel?.font = .monospacedDigitSystemFont(ofSize: 14, weight: .semibold)
        btn.setTitleColor(AppColors.primary, for: .normal)
        btn.backgroundColor = AppColors.surfaceContainerHigh
        btn.layer.cornerRadius = 8
        return btn
    }()

    private let speedOptions: [Float] = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
    private var currentSpeedIndex: Int = 2 // 1.0x

    // 操作按钮
    private let formatButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = AppColors.surfaceContainerHigh
        btn.layer.cornerRadius = 8
        btn.layer.borderWidth = 0.5
        btn.layer.borderColor = AppColors.borderMedium.cgColor
        return btn
    }()

    private let exportButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = AppColors.success
        btn.layer.cornerRadius = 8
        return btn
    }()

    // 音频增强面板
    private let enhancementView = AudioEnhancementView()

    // 元数据卡片
    private let metaCard: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.glassCard
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 0.5
        view.layer.borderColor = AppColors.borderSubtle.cgColor
        return view
    }()

    // MARK: - Initialization

    init(audioURL: URL, fileName: String, fileSize: Double, duration: Double) {
        self.audioURL = audioURL
        self.fileName = fileName
        self.fileSize = fileSize
        self.duration = duration
        super.init(nibName: nil, bundle: nil)
        
        let ext = audioURL.pathExtension.lowercased()
        if ext == "mp3" {
            self.selectedFormat = .mp3
        } else if ext == "wav" {
            self.selectedFormat = .wav
        } else {
            self.selectedFormat = .m4a
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAudioPlayer()
        setupActions()
        setupEnhancementViewCallbacks()
        updateUI()

        // 确保播放按钮初始状态正确（未播放）
        updatePlayPauseButton(isPlaying: false)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopPlayback()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = AppColors.surfaceContainer
        title = "conversion.title".localized

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        setupVisualizationArea()
        setupVolumeAndSpeedControls()
        setupControlsSection()
        setupEnhancementPanel()
        setupMetaCard()
    }

    private func setupVisualizationArea() {
        contentView.addSubview(visualizationContainer)

        visualizationContainer.addSubview(backgroundImageView)
        visualizationContainer.addSubview(waveformView)
        visualizationContainer.addSubview(centerPlayButton)
        visualizationContainer.addSubview(fileNameLabel)
        visualizationContainer.addSubview(metaInfoStack)

        visualizationContainer.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(220)
        }

        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        waveformView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(12)
            make.height.equalTo(160)
        }

        centerPlayButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.trailing.equalToSuperview().offset(-12)
            make.size.equalTo(36)
        }

        fileNameLabel.snp.makeConstraints { make in
            make.top.equalTo(waveformView.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(12)
        }

        metaInfoStack.snp.makeConstraints { make in
            make.top.equalTo(fileNameLabel.snp.bottom).offset(8)
            make.centerX.equalToSuperview()
            make.bottom.lessThanOrEqualToSuperview().offset(-16)
        }

        // 设置背景图片（抽象音频波形）
        backgroundImageView.image = createGradientImage()
    }

    private func setupControlsSection() {
        let controlsContainer = UIView()
        contentView.addSubview(controlsContainer)

        controlsContainer.snp.makeConstraints { make in
            make.top.equalTo(volumeContainer.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }

        // 进度条
        controlsContainer.addSubview(progressSlider)
        controlsContainer.addSubview(currentTimeLabel)
        controlsContainer.addSubview(remainingTimeLabel)

        progressSlider.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }

        currentTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(4)
            make.leading.equalToSuperview().offset(4)
        }

        remainingTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(4)
            make.trailing.equalToSuperview().offset(-4)
        }

        // 播放控制按钮
        let playbackStack = UIStackView(arrangedSubviews: [rewindButton, playPauseButton, forwardButton])
        playbackStack.axis = .horizontal
        playbackStack.spacing = 24
        playbackStack.alignment = .center
        playbackStack.distribution = .equalCentering

        controlsContainer.addSubview(playbackStack)

        playbackStack.snp.makeConstraints { make in
            make.top.equalTo(currentTimeLabel.snp.bottom).offset(24)
            make.centerX.equalToSuperview()
        }

        rewindButton.snp.makeConstraints { make in
            make.size.equalTo(48)
        }

        playPauseButton.snp.makeConstraints { make in
            make.size.equalTo(80)
        }

        forwardButton.snp.makeConstraints { make in
            make.size.equalTo(48)
        }

        // 操作按钮
        let buttonStack = UIStackView(arrangedSubviews: [formatButton, exportButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 8
        buttonStack.distribution = .fillEqually

        controlsContainer.addSubview(buttonStack)

        buttonStack.snp.makeConstraints { make in
            make.top.equalTo(playbackStack.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(48)
            make.bottom.equalToSuperview()
        }

        setupButtonContent()
    }

    private func setupVolumeAndSpeedControls() {
        // 音量控制
        contentView.addSubview(volumeContainer)
        volumeContainer.addSubview(volumeIcon)
        volumeContainer.addSubview(volumeSlider)

        volumeContainer.snp.makeConstraints { make in
            make.top.equalTo(visualizationContainer.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(20)
            make.width.equalToSuperview().multipliedBy(0.5).offset(-28)
            make.height.equalTo(44)
        }

        volumeIcon.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(20)
        }

        volumeSlider.snp.makeConstraints { make in
            make.leading.equalTo(volumeIcon.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalToSuperview()
        }

        // 速度控制
        contentView.addSubview(speedContainer)
        speedContainer.addSubview(speedIcon)
        speedContainer.addSubview(speedButton)

        speedContainer.snp.makeConstraints { make in
            make.top.equalTo(visualizationContainer.snp.bottom).offset(24)
            make.trailing.equalToSuperview().offset(-20)
            make.width.equalTo(120)
            make.height.equalTo(44)
        }

        speedIcon.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(20)
        }

        speedButton.snp.makeConstraints { make in
            make.leading.equalTo(speedIcon.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalToSuperview()
            make.height.equalTo(32)
        }
    }

    private func setupEnhancementPanel() {
        contentView.addSubview(enhancementView)
        enhancementView.snp.makeConstraints { make in
            make.top.equalTo(volumeContainer.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
    }

    private func setupButtonContent() {
        // 格式按钮
        let formatIcon = UIImageView(image: UIImage(systemName: "slider.horizontal.3"))
        formatIcon.tintColor = AppColors.textPrimary
        let formatLabel = UILabel()
        formatLabel.text = "conversion.modifyFormat".localized
        formatLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        formatLabel.textColor = AppColors.textPrimary

        formatButton.addSubview(formatIcon)
        formatButton.addSubview(formatLabel)

        formatIcon.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
        }

        formatLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(formatIcon.snp.trailing).offset(8)
        }

        // 导出按钮
        let exportIcon = UIImageView(image: UIImage(systemName: "square.and.arrow.up"))
        exportIcon.tintColor = UIColor(red: 0.0, green: 0.39, blue: 0.05, alpha: 1.0)
        let exportLabel = UILabel()
        exportLabel.text = "conversion.export".localized
        exportLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        exportLabel.textColor = UIColor(red: 0.0, green: 0.39, blue: 0.05, alpha: 1.0)

        exportButton.addSubview(exportIcon)
        exportButton.addSubview(exportLabel)

        exportIcon.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
        }

        exportLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(exportIcon.snp.trailing).offset(8)
        }
    }

    private func setupMetaCard() {
        contentView.addSubview(metaCard)

        metaCard.snp.makeConstraints { make in
            make.top.equalTo(enhancementView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().offset(-24)
        }

        let rows = [
            ("conversion.currentSampleRate".localized, "48 kHz"),
            ("conversion.bitrate".localized, "320 kbps"),
            ("conversion.targetFormat".localized, selectedFormat.displayName)
        ]

        var previousView: UIView?

        for (index, row) in rows.enumerated() {
            let result = createMetaRow(title: row.0, value: row.1, isLast: index == rows.count - 1)
            let rowContainer = result.view
            metaCard.addSubview(rowContainer)

            if index == 2 {
                self.targetFormatValueLabel = result.valueLabel
            }

            rowContainer.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(16)
                if let previous = previousView {
                    make.top.equalTo(previous.snp.bottom)
                } else {
                    make.top.equalToSuperview()
                }
                if index == rows.count - 1 {
                    make.bottom.equalToSuperview()
                }
            }

            previousView = rowContainer
        }
    }

    private func createMetaRow(title: String, value: String, isLast: Bool) -> (view: UIView, valueLabel: UILabel) {
        let container = UIView()

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        titleLabel.textColor = AppColors.textSecondary
        titleLabel.numberOfLines = 1

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        valueLabel.textColor = value.contains("M4A") ? AppColors.success : AppColors.textPrimary
        valueLabel.numberOfLines = 1
        if value.contains("M4A") {
            valueLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .bold)
        }

        container.addSubview(titleLabel)
        container.addSubview(valueLabel)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview()
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(isLast ? -12 : -12)
            make.trailing.lessThanOrEqualTo(valueLabel.snp.leading).offset(-16)
        }

        valueLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(titleLabel)
            make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(16)
        }

        // 设置内容压缩和拉伸优先级
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        valueLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        valueLabel.setContentHuggingPriority(.required, for: .horizontal)

        if !isLast {
            let separator = UIView()
            separator.backgroundColor = AppColors.borderSubtle
            container.addSubview(separator)

            separator.snp.makeConstraints { make in
                make.leading.trailing.bottom.equalToSuperview()
                make.height.equalTo(0.5)
            }
        }

        return (container, valueLabel)
    }

    private func setupActions() {
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
        rewindButton.addTarget(self, action: #selector(rewindTapped), for: .touchUpInside)
        forwardButton.addTarget(self, action: #selector(forwardTapped), for: .touchUpInside)
        progressSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        formatButton.addTarget(self, action: #selector(formatTapped), for: .touchUpInside)
        exportButton.addTarget(self, action: #selector(exportTapped), for: .touchUpInside)
        centerPlayButton.addTarget(self, action: #selector(centerPlayTapped), for: .touchUpInside)

        // Volume control
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)

        // Speed control
        speedButton.addTarget(self, action: #selector(speedTapped), for: .touchUpInside)
    }

    private func setupEnhancementViewCallbacks() {
        enhancementView.onGainChanged = { [weak self] gain in
            self?.currentGain = gain
            self?.applyAudioEnhancements()
        }

        enhancementView.onEQPresetSelected = { [weak self] preset in
            self?.currentEQPreset = preset
            self?.applyAudioEnhancements()
        }

        enhancementView.onDRCToggled = { [weak self] enabled in
            self?.currentDRCEnabled = enabled
            self?.applyAudioEnhancements()
        }
    }

    private func applyAudioEnhancements() {
        audioProcessor.setGain(currentGain)
        audioProcessor.setEQPreset(currentEQPreset)
        audioProcessor.setDRCEnabled(currentDRCEnabled)
    }

    // MARK: - Audio Player

    private func setupAudioPlayer() {
        do {
            // Configure audio session for playback
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)

            audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
            audioPlayer?.volume = volumeSlider.value
            audioPlayer?.enableRate = true
            audioPlayer?.rate = speedOptions[currentSpeedIndex]

            progressSlider.maximumValue = Float(audioPlayer?.duration ?? 0)
            progressSlider.value = 0 // 初始化进度条为0
            updateTimeLabels()
            waveformView.updateProgress(0.0) // 初始化波形进度为0
        } catch {
            print("❌ Failed to setup audio player: \(error)")
        }
    }

    private func startProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateProgress()
        }
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
    }

    private func updateProgress() {
        guard let player = audioPlayer else { return }
        progressSlider.value = Float(player.currentTime)
        updateTimeLabels()

        let duration = player.duration
        guard duration > 0 && !duration.isNaN && !duration.isInfinite else {
            waveformView.updateProgress(0)
            return
        }
        let progress = Float(player.currentTime / duration)
        waveformView.updateProgress(progress)
    }

    private func updateTimeLabels() {
        guard let player = audioPlayer else { return }
        currentTimeLabel.text = formatTime(player.currentTime)
        remainingTimeLabel.text = "-\(formatTime(player.duration - player.currentTime))"
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func stopPlayback() {
        audioPlayer?.stop()
        stopProgressTimer()
        updatePlayPauseButton(isPlaying: false)
    }

    // MARK: - Actions

    @objc private func playPauseTapped() {
        guard let player = audioPlayer else { return }

        if player.isPlaying {
            player.pause()
            stopProgressTimer()
            updatePlayPauseButton(isPlaying: false)
        } else {
            player.play()
            startProgressTimer()
            updatePlayPauseButton(isPlaying: true)
        }
    }

    @objc private func centerPlayTapped() {
        guard let player = audioPlayer else { return }

        if player.isPlaying {
            player.pause()
            stopProgressTimer()
            updatePlayPauseButton(isPlaying: false)
        } else {
            player.play()
            startProgressTimer()
            updatePlayPauseButton(isPlaying: true)
        }
    }

    // MARK: - AVAudioPlayerDelegate

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        stopProgressTimer()
        progressSlider.value = 0
        player.currentTime = 0
        updateTimeLabels()
        waveformView.updateProgress(0)
        updatePlayPauseButton(isPlaying: false)
    }

    @objc private func rewindTapped() {
        guard let player = audioPlayer else { return }
        player.currentTime = max(0, player.currentTime - 10)
        updateProgress()
    }

    @objc private func forwardTapped() {
        guard let player = audioPlayer else { return }
        player.currentTime = min(player.duration, player.currentTime + 30)
        updateProgress()
    }

    @objc private func sliderChanged() {
        guard let player = audioPlayer else { return }
        player.currentTime = TimeInterval(progressSlider.value)
        updateTimeLabels()
    }

    @objc private func volumeChanged() {
        audioPlayer?.volume = volumeSlider.value

        // Update volume icon
        let volumeLevel: String
        if volumeSlider.value == 0 {
            volumeLevel = "speaker.slash.fill"
        } else if volumeSlider.value < 0.3 {
            volumeLevel = "speaker.wave.1.fill"
        } else if volumeSlider.value < 0.7 {
            volumeLevel = "speaker.wave.2.fill"
        } else {
            volumeLevel = "speaker.wave.3.fill"
        }
        volumeIcon.image = UIImage(systemName: volumeLevel)
    }

    @objc private func speedTapped() {
        currentSpeedIndex = (currentSpeedIndex + 1) % speedOptions.count
        let newSpeed = speedOptions[currentSpeedIndex]
        audioPlayer?.rate = newSpeed
        speedButton.setTitle(String(format: "%.2gx", newSpeed), for: .normal)
    }

    @objc private func formatTapped() {
        let alert = UIAlertController(title: "conversion.selectFormat".localized, message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "M4A (AAC)", style: .default) { [weak self] _ in
            self?.updateFormatSelection("M4A (AAC)")
        })
        alert.addAction(UIAlertAction(title: "MP3", style: .default) { [weak self] _ in
            self?.updateFormatSelection("MP3")
        })
        alert.addAction(UIAlertAction(title: "WAV", style: .default) { [weak self] _ in
            self?.updateFormatSelection("WAV")
        })
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    private func updateFormatSelection(_ format: String) {
        targetFormatValueLabel?.text = format
        if format.contains("MP3") {
            selectedFormat = .mp3
            targetFormatValueLabel?.textColor = AppColors.textPrimary
            targetFormatValueLabel?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        } else if format.contains("WAV") {
            selectedFormat = .wav
            targetFormatValueLabel?.textColor = AppColors.textPrimary
            targetFormatValueLabel?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        } else {
            selectedFormat = .m4a
            targetFormatValueLabel?.textColor = AppColors.success
            targetFormatValueLabel?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .bold)
        }
    }

    @objc private func exportTapped() {
        let originalExtension = audioURL.pathExtension.lowercased()
        let targetExtension = selectedFormat.fileExtension.lowercased()
        
        let needsEnhancement = currentGain != 0 || currentEQPreset != .balanced || currentDRCEnabled
        let needsTranscode = originalExtension != targetExtension
        
        if needsEnhancement {
            exportWithEnhancementsAndTranscode()
        } else if needsTranscode {
            transcodeAndExport()
        } else {
            // Direct export of original file
            let activityVC = UIActivityViewController(activityItems: [audioURL], applicationActivities: nil)
            present(activityVC, animated: true)
        }
    }

    private func exportWithEnhancementsAndTranscode() {
        let loadingAlert = UIAlertController(title: "common.processing".localized, message: "common.applying".localized, preferredStyle: .alert)
        present(loadingAlert, animated: true)

        // Step 1: Apply enhancements to temporary M4A file
        let tempM4AName = "enhanced_temp_\(UUID().uuidString).m4a"
        let tempM4AURL = FileManager.default.temporaryDirectory.appendingPathComponent(tempM4AName)

        audioProcessor.setGain(currentGain)
        audioProcessor.setEQPreset(currentEQPreset)
        audioProcessor.setDRCEnabled(currentDRCEnabled)

        audioProcessor.processAndExport(inputURL: audioURL, outputURL: tempM4AURL) { [weak self] result in
            guard let self = self else {
                loadingAlert.dismiss(animated: true)
                return
            }
            
            switch result {
            case .success(let enhancedM4AURL):
                if self.selectedFormat == .m4a {
                    loadingAlert.dismiss(animated: true) {
                        let activityVC = UIActivityViewController(activityItems: [enhancedM4AURL], applicationActivities: nil)
                        self.present(activityVC, animated: true)
                    }
                } else {
                    // Step 2: Transcode the enhanced M4A to the selected format
                    let outputName = "enhanced_\(UUID().uuidString).\(self.selectedFormat.fileExtension)"
                    let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(outputName)
                    
                    let processor = VideoProcessor()
                    processor.setOutputFormat(self.selectedFormat)
                    
                    processor.convertVideoToAudio(inputURL: enhancedM4AURL, outputURL: outputURL) { [weak self] transcodeResult in
                        // Clean up temp enhanced M4A
                        try? FileManager.default.removeItem(at: enhancedM4AURL)
                        
                        DispatchQueue.main.async {
                            loadingAlert.dismiss(animated: true) {
                                switch transcodeResult {
                                case .success(let finalURL):
                                    let activityVC = UIActivityViewController(activityItems: [finalURL], applicationActivities: nil)
                                    self?.present(activityVC, animated: true)
                                case .failure(let error):
                                    self?.showErrorAlert(error.localizedDescription)
                                }
                            }
                        }
                    }
                }
                
            case .failure(let error):
                loadingAlert.dismiss(animated: true) {
                    self.showErrorAlert(error.localizedDescription)
                }
            }
        }
    }

    private func transcodeAndExport() {
        let loadingAlert = UIAlertController(title: "common.processing".localized, message: "common.applying".localized, preferredStyle: .alert)
        present(loadingAlert, animated: true)
        
        let outputName = "transcoded_\(UUID().uuidString).\(selectedFormat.fileExtension)"
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent(outputName)
        
        let processor = VideoProcessor()
        processor.setOutputFormat(selectedFormat)
        
        processor.convertVideoToAudio(inputURL: audioURL, outputURL: outputURL) { [weak self] result in
            DispatchQueue.main.async {
                loadingAlert.dismiss(animated: true) {
                    switch result {
                    case .success(let finalURL):
                        let activityVC = UIActivityViewController(activityItems: [finalURL], applicationActivities: nil)
                        self?.present(activityVC, animated: true)
                    case .failure(let error):
                        self?.showErrorAlert(error.localizedDescription)
                    }
                }
            }
        }
    }

    private func showErrorAlert(_ message: String) {
        let errorAlert = UIAlertController(title: "common.exportFailed".localized, message: message, preferredStyle: .alert)
        errorAlert.addAction(UIAlertAction(title: "common.ok".localized, style: .default))
        present(errorAlert, animated: true)
    }

    private func updateUI() {
        fileNameLabel.text = fileName

        // 文件大小
        let sizeLabel = UILabel()
        sizeLabel.text = String(format: "%.1f MB", fileSize / (1024 * 1024))
        sizeLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        sizeLabel.textColor = AppColors.textSecondary

        // 时长
        let durationLabel = UILabel()
        durationLabel.text = formatTime(duration)
        durationLabel.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        durationLabel.textColor = AppColors.textSecondary

        // 分隔点
        let dot = UIView()
        dot.backgroundColor = AppColors.textSecondary.withAlphaComponent(0.4)
        dot.layer.cornerRadius = 2
        dot.snp.makeConstraints { make in
            make.size.equalTo(4)
        }

        // 标签
        let badge = UILabel()
        badge.text = "conversion.highRes".localized
        badge.font = .systemFont(ofSize: 10, weight: .bold)
        badge.textColor = AppColors.primary
        badge.backgroundColor = AppColors.surfaceContainerHigh
        badge.layer.cornerRadius = 4
        badge.clipsToBounds = true
        badge.textAlignment = .center
        badge.snp.makeConstraints { make in
            make.height.equalTo(20)
            make.width.greaterThanOrEqualTo(60)
        }

        metaInfoStack.addArrangedSubview(sizeLabel)
        metaInfoStack.addArrangedSubview(dot)
        metaInfoStack.addArrangedSubview(durationLabel)
        metaInfoStack.addArrangedSubview(badge)
    }

    private func updatePlayPauseButton(isPlaying: Bool) {
        let imageName = isPlaying ? "pause.circle.fill" : "play.circle.fill"
        playPauseButton.setImage(UIImage(systemName: imageName), for: .normal)

        // Update center play button - toggle between play and pause
        let centerImageName = isPlaying ? "pause.circle.fill" : "play.circle.fill"
        centerPlayButton.setImage(UIImage(systemName: centerImageName)?.withConfiguration(UIImage.SymbolConfiguration(pointSize: 36, weight: .medium)), for: .normal)
    }

    // MARK: - Helpers

    private static func createThumbImage() -> UIImage {
        let size = CGSize(width: 12, height: 12)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
            AppColors.primary.setStroke()
            context.cgContext.setLineWidth(2)
            context.cgContext.strokeEllipse(in: CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1))
        }
    }

    private func createGradientImage() -> UIImage {
        let size = CGSize(width: 400, height: 400)
        return UIGraphicsImageRenderer(size: size).image { context in
            let colors = [
                AppColors.primary.withAlphaComponent(0.3).cgColor,
                UIColor.clear.cgColor
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                     colors: colors as CFArray,
                                     locations: [0, 1])!
            context.cgContext.drawRadialGradient(gradient,
                                                startCenter: CGPoint(x: size.width/2, y: size.height/2),
                                                startRadius: 0,
                                                endCenter: CGPoint(x: size.width/2, y: size.height/2),
                                                endRadius: size.width/2,
                                                options: [])
        }
    }
}