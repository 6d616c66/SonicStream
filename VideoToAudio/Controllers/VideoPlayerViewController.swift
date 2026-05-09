//
//  VideoPlayerViewController.swift
//  VideoToAudio
//
//  全屏视频播放预览页面
//

import UIKit
import AVFoundation
import AVKit
import SnapKit

class VideoPlayerViewController: UIViewController {
    
    // MARK: - Properties
    
    private var videoURL: URL
    private var fileName: String
    private var resolution: String
    private var frameRate: String
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var timeObserver: Any?
    private var isPlaying = false
    
    // MARK: - UI Components
    
    // 视频容器
    private let videoContainerView = UIView()
    
    // 视频缩略图（加载时显示）
    private let thumbnailImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()
    
    // 渐变遮罩层
    private let gradientOverlayView: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }()
    
    // 顶部导航栏
    private let topBar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        return view
    }()
    
    private let closeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "xmark"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 10, weight: .regular)
        label.textColor = UIColor.white.withAlphaComponent(0.7)
        label.textAlignment = .center
        return label
    }()
    
    private let moreButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    // 中央播放按钮
    private let centerPlayButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        btn.layer.cornerRadius = 32
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        btn.setImage(UIImage(systemName: "play.fill"), for: .normal)
        btn.tintColor = .white
        btn.alpha = 1
        return btn
    }()
    
    // 底部控制区域
    private let bottomControlsContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    // 进度条
    private let progressSlider: UISlider = {
        let slider = UISlider()
        slider.minimumTrackTintColor = AppColors.primary
        slider.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.2)
        slider.setThumbImage(createSliderThumb(), for: .normal)
        return slider
    }()
    
    private let currentTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.9)
        label.text = "00:00"
        return label
    }()
    
    private let totalTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.9)
        label.text = "00:00"
        label.textAlignment = .right
        return label
    }()
    
    // 播放控制按钮
    private let previousButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "backward.end.fill"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    private let playPauseButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = .white
        btn.layer.cornerRadius = 28
        btn.setImage(UIImage(systemName: "play.fill"), for: .normal)
        btn.tintColor = .black
        return btn
    }()
    
    private let nextButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "forward.end.fill"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    private let volumeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        btn.layer.cornerRadius = 20
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        btn.setImage(UIImage(systemName: "speaker.wave.2.fill"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    private let fullscreenButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        btn.layer.cornerRadius = 20
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        btn.setImage(UIImage(systemName: "arrow.up.left.and.arrow.down.right"), for: .normal)
        btn.tintColor = .white
        return btn
    }()
    
    // 页面指示器
    private let pageControl: UIPageControl = {
        let pc = UIPageControl()
        pc.numberOfPages = 3
        pc.currentPage = 1
        pc.pageIndicatorTintColor = UIColor.white.withAlphaComponent(0.2)
        pc.currentPageIndicatorTintColor = .white
        return pc
    }()
    
    // MARK: - Initialization
    
    init(videoURL: URL, fileName: String, resolution: String = "1080P", frameRate: String = "24fps") {
        self.videoURL = videoURL
        self.fileName = fileName
        self.resolution = resolution
        self.frameRate = frameRate
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPlayer()
        setupActions()
        setupGestures()
        updateUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 隐藏导航栏和状态栏
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pauseVideo()
        // Only manage nav bar if we're being popped from a nav controller, not dismissed
        if presentingViewController == nil {
            navigationController?.setNavigationBarHidden(false, animated: animated)
        }
    }
    
    override var prefersStatusBarHidden: Bool {
        return true
    }
    
    override var prefersHomeIndicatorAutoHidden: Bool {
        return true
    }
    
    deinit {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        // 视频容器
        view.addSubview(videoContainerView)
        videoContainerView.addSubview(thumbnailImageView)
        
        videoContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        thumbnailImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        // 渐变遮罩
        view.addSubview(gradientOverlayView)
        gradientOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        setupGradientLayer()
        
        // 顶部栏
        setupTopBar()
        
        // 中央播放按钮
        view.addSubview(centerPlayButton)
        centerPlayButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(64)
        }
        
        // 底部控制区域
        setupBottomControls()
    }
    
    private func setupGradientLayer() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        gradientLayer.colors = [
            UIColor.black.withAlphaComponent(0.4).cgColor,
            UIColor.clear.cgColor,
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.6).cgColor
        ]
        gradientLayer.locations = [0, 0.2, 0.8, 1.0]
        gradientOverlayView.layer.addSublayer(gradientLayer)
    }
    
    private func setupTopBar() {
        view.addSubview(topBar)

        topBar.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(ScreenUtils.topBarHeight)
        }

        let titleStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        titleStack.axis = .vertical
        titleStack.spacing = 2
        titleStack.alignment = .center

        topBar.addSubview(closeButton)
        topBar.addSubview(titleStack)
        topBar.addSubview(moreButton)

        closeButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.bottom.equalToSuperview().offset(-10)
            make.size.equalTo(44)
        }

        titleStack.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(closeButton.snp.trailing).offset(16)
            make.trailing.lessThanOrEqualTo(moreButton.snp.leading).offset(-16)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview().offset(-10)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalToSuperview().offset(-10)
            make.size.equalTo(44)
        }
    }
    
    private func setupBottomControls() {
        view.addSubview(bottomControlsContainer)
        
        bottomControlsContainer.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-40)
        }
        
        // 进度条区域
        let progressContainer = UIView()
        bottomControlsContainer.addSubview(progressContainer)
        
        progressContainer.addSubview(progressSlider)
        progressContainer.addSubview(currentTimeLabel)
        progressContainer.addSubview(totalTimeLabel)
        
        progressContainer.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        progressSlider.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        currentTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(8)
            make.leading.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        totalTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(8)
            make.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        
        // 控制按钮区域
        let controlsContainer = UIView()
        bottomControlsContainer.addSubview(controlsContainer)
        
        controlsContainer.snp.makeConstraints { make in
            make.top.equalTo(progressContainer.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview()
        }
        
        // 左侧播放控制
        let playControlStack = UIStackView(arrangedSubviews: [previousButton, playPauseButton, nextButton])
        playControlStack.axis = .horizontal
        playControlStack.spacing = 24
        playControlStack.alignment = .center
        
        controlsContainer.addSubview(playControlStack)
        
        playControlStack.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
        }
        
        previousButton.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
        
        playPauseButton.snp.makeConstraints { make in
            make.size.equalTo(56)
        }
        
        nextButton.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
        
        // 右侧功能按钮
        let functionStack = UIStackView(arrangedSubviews: [volumeButton, fullscreenButton])
        functionStack.axis = .horizontal
        functionStack.spacing = 12
        functionStack.alignment = .center
        
        controlsContainer.addSubview(functionStack)
        
        functionStack.snp.makeConstraints { make in
            make.trailing.centerY.equalToSuperview()
        }
        
        volumeButton.snp.makeConstraints { make in
            make.size.equalTo(40)
        }
        
        fullscreenButton.snp.makeConstraints { make in
            make.size.equalTo(40)
        }
        
        // 页面指示器
        bottomControlsContainer.addSubview(pageControl)
        
        pageControl.snp.makeConstraints { make in
            make.top.equalTo(controlsContainer.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    private func setupPlayer() {
        player = AVPlayer(url: videoURL)
        
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspectFill
        playerLayer?.frame = view.bounds
        
        if let playerLayer = playerLayer {
            videoContainerView.layer.insertSublayer(playerLayer, at: 0)
        }
        
        // 监听播放进度
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.updateProgress(time: time)
        }
        
        // 监听播放结束
        NotificationCenter.default.addObserver(self,
                                             selector: #selector(playerDidFinishPlaying),
                                             name: .AVPlayerItemDidPlayToEndTime,
                                             object: player?.currentItem)
        
        // 设置进度条最大值
        if let duration = player?.currentItem?.asset.duration {
            let seconds = CMTimeGetSeconds(duration)
            if !seconds.isNaN && !seconds.isInfinite {
                progressSlider.maximumValue = Float(seconds)
                totalTimeLabel.text = formatTime(seconds)
            }
        }
        
        // 生成缩略图
        generateThumbnail()
    }
    
    private func setupActions() {
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        moreButton.addTarget(self, action: #selector(moreTapped), for: .touchUpInside)
        centerPlayButton.addTarget(self, action: #selector(centerPlayTapped), for: .touchUpInside)
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
        previousButton.addTarget(self, action: #selector(previousTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        volumeButton.addTarget(self, action: #selector(volumeTapped), for: .touchUpInside)
        fullscreenButton.addTarget(self, action: #selector(fullscreenTapped), for: .touchUpInside)
        progressSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        progressSlider.addTarget(self, action: #selector(sliderTouchBegan), for: .touchDown)
        progressSlider.addTarget(self, action: #selector(sliderTouchEnded), for: [.touchUpInside, .touchUpOutside])
    }
    
    private func setupGestures() {
        // 单击显示/隐藏控制
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        view.addGestureRecognizer(tapGesture)
        
        // 双击播放/暂停
        let doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap))
        doubleTapGesture.numberOfTapsRequired = 2
        view.addGestureRecognizer(doubleTapGesture)
        
        tapGesture.require(toFail: doubleTapGesture)
    }
    
    // MARK: - Player Control
    
    private func playVideo() {
        player?.play()
        isPlaying = true
        updatePlayPauseButton()
        hideCenterPlayButton()
    }
    
    private func pauseVideo() {
        player?.pause()
        isPlaying = false
        updatePlayPauseButton()
        showCenterPlayButton()
    }
    
    private func updateProgress(time: CMTime) {
        let seconds = CMTimeGetSeconds(time)
        if !seconds.isNaN && !seconds.isInfinite {
            progressSlider.value = Float(seconds)
            currentTimeLabel.text = formatTime(seconds)
            
            if let duration = player?.currentItem?.duration {
                let totalSeconds = CMTimeGetSeconds(duration)
                if !totalSeconds.isNaN && !totalSeconds.isInfinite {
                    totalTimeLabel.text = formatTime(totalSeconds)
                }
            }
        }
    }
    
    private func updatePlayPauseButton() {
        let imageName = isPlaying ? "pause.fill" : "play.fill"
        playPauseButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    private func showCenterPlayButton() {
        UIView.animate(withDuration: 0.3) {
            self.centerPlayButton.alpha = 1
        }
    }
    
    private func hideCenterPlayButton() {
        UIView.animate(withDuration: 0.3) {
            self.centerPlayButton.alpha = 0
        }
    }
    
    private func generateThumbnail() {
        let asset = AVAsset(url: videoURL)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true
        
        let time = CMTime(seconds: 1, preferredTimescale: 60)
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                let thumbnail = UIImage(cgImage: cgImage)
                
                DispatchQueue.main.async {
                    self?.thumbnailImageView.image = thumbnail
                }
            } catch {
                print("❌ Failed to generate thumbnail: \(error)")
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    @objc private func moreTapped() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "player.convertToAudio".localized, style: .default) { [weak self] _ in
            self?.convertToAudio()
        })
        alert.addAction(UIAlertAction(title: "player.shareVideo".localized, style: .default) { [weak self] _ in
            self?.shareVideo()
        })
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func centerPlayTapped() {
        playVideo()
    }
    
    @objc private func playPauseTapped() {
        if isPlaying {
            pauseVideo()
        } else {
            playVideo()
        }
    }
    
    @objc private func previousTapped() {
        // 跳转到开始
        player?.seek(to: .zero)
    }
    
    @objc private func nextTapped() {
        // 跳转到结束
        if let duration = player?.currentItem?.duration {
            player?.seek(to: duration)
        }
    }
    
    @objc private func volumeTapped() {
        // 切换静音
        player?.isMuted.toggle()
        let imageName = player?.isMuted == true ? "speaker.slash.fill" : "speaker.wave.2.fill"
        volumeButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @objc private func fullscreenTapped() {
        // 使用系统播放器全屏
        let playerVC = AVPlayerViewController()
        playerVC.player = player
        present(playerVC, animated: true) {
            self.player?.play()
        }
    }
    
    @objc private func sliderChanged() {
        let seconds = Double(progressSlider.value)
        let time = CMTime(seconds: seconds, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player?.seek(to: time)
    }
    
    @objc private func sliderTouchBegan() {
        pauseVideo()
    }
    
    @objc private func sliderTouchEnded() {
        playVideo()
    }
    
    @objc private func handleTap() {
        // 切换控制显示/隐藏
        let isHidden = topBar.alpha == 0
        UIView.animate(withDuration: 0.3) {
            self.topBar.alpha = isHidden ? 1 : 0
            self.bottomControlsContainer.alpha = isHidden ? 1 : 0
        }
    }
    
    @objc private func handleDoubleTap() {
        if isPlaying {
            pauseVideo()
        } else {
            playVideo()
        }
    }
    
    @objc private func playerDidFinishPlaying() {
        pauseVideo()
        player?.seek(to: .zero)
    }
    
    // MARK: - Helper Methods
    
    private func updateUI() {
        titleLabel.text = "\("player.preview".localized)：\(fileName)"
        subtitleLabel.text = "\(resolution) • \(frameRate)"
    }
    
    private func formatTime(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
    
    private func convertToAudio() {
        dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            // 通知主页面进行转换
            NotificationCenter.default.post(name: NSNotification.Name("ConvertVideoToAudio"),
                                          object: nil,
                                          userInfo: ["videoURL": self.videoURL])
        }
    }
    
    private func shareVideo() {
        let activityVC = UIActivityViewController(activityItems: [videoURL], applicationActivities: nil)
        present(activityVC, animated: true)
    }
    
    private static func createSliderThumb() -> UIImage {
        let size = CGSize(width: 12, height: 12)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
            context.cgContext.setShadow(offset: .zero, blur: 5, color: UIColor.black.withAlphaComponent(0.5).cgColor)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoContainerView.bounds
        
        // 更新渐变层
        if let gradientLayer = gradientOverlayView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = gradientOverlayView.bounds
        }
    }
}
