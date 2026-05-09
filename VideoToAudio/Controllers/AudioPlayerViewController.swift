import UIKit
import AVKit
import SnapKit

class AudioPlayerViewController: UIViewController {
    private let audioURL: URL
    private var player: AVPlayer?
    private var timeObserver: Any?
    
    private let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "play.fill"), for: .normal)
        return button
    }()
    
    private let progressSlider: UISlider = {
        let slider = UISlider()
        return slider
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()
    
    init(audioURL: URL) {
        self.audioURL = audioURL
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        
        player = AVPlayer(url: audioURL)
        setupTimeObserver()
    }
    
    private func setupUI() {
        let stackView = UIStackView(arrangedSubviews: [progressSlider, timeLabel, playButton])
        stackView.axis = .vertical
        stackView.spacing = 20
        view.addSubview(stackView)
        
        stackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.equalToSuperview().offset(40)
            make.trailing.equalToSuperview().offset(-40)
        }
        
        playButton.addTarget(self, action: #selector(togglePlayback), for: .touchUpInside)
        progressSlider.addTarget(self, action: #selector(seekAudio), for: .valueChanged)
    }
    
    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self, let duration = self.player?.currentItem?.duration.seconds else { return }
            let currentTime = time.seconds
            self.progressSlider.maximumValue = Float(duration)
            self.progressSlider.value = Float(currentTime)
            self.timeLabel.text = "\(self.formatTime(currentTime)) / \(self.formatTime(duration))"
        }
    }
    
    @objc private func togglePlayback() {
        if player?.timeControlStatus == .playing {
            player?.pause()
            playButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        } else {
            player?.play()
            playButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        }
    }
    
    @objc private func seekAudio() {
        let time = CMTime(seconds: Double(progressSlider.value), preferredTimescale: 600)
        player?.seek(to: time)
    }
    
    private func formatTime(_ seconds: Double) -> String {
        let minutes = Int(seconds) / 60
        let seconds = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    deinit {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
        }
    }
}
