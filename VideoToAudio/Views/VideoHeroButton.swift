import UIKit
import SnapKit

class VideoHeroButton: UIButton {
    
    private let iconContainer = UIView()
    private let btnTitleLabel = UILabel()
    private let btnSubtitleLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        // Glassmorphism effect
        backgroundColor = UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 0.7)
        layer.cornerRadius = 16
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        
        // Gradient overlay
        let gradient = CAGradientLayer()
        gradient.colors = [UIColor(red: 0.29, green: 0.56, blue: 1.0, alpha: 0.1).cgColor, UIColor.clear.cgColor]
        gradient.frame = bounds
        layer.insertSublayer(gradient, at: 0)
        
        iconContainer.backgroundColor = UIColor(red: 0.29, green: 0.56, blue: 1.0, alpha: 1.0)
        iconContainer.layer.cornerRadius = 32
        iconContainer.isUserInteractionEnabled = false
        addSubview(iconContainer)
        
        let addIcon = UIImageView(image: UIImage(systemName: "plus"))
        addIcon.tintColor = .white
        addIcon.isUserInteractionEnabled = false
        iconContainer.addSubview(addIcon)
        
        btnTitleLabel.text = "converter.addVideo".localized
        btnTitleLabel.textColor = .white
        btnTitleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        btnTitleLabel.isUserInteractionEnabled = false
        addSubview(btnTitleLabel)

        btnSubtitleLabel.text = "converter.supportedFormats".localized
        btnSubtitleLabel.textColor = UIColor(red: 0.54, green: 0.56, blue: 0.63, alpha: 1.0)
        btnSubtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        btnSubtitleLabel.isUserInteractionEnabled = false
        addSubview(btnSubtitleLabel)
        
        iconContainer.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(32)
            make.size.equalTo(64)
        }
        
        addIcon.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        btnTitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(iconContainer.snp.bottom).offset(16)
        }
        
        btnSubtitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(btnTitleLabel.snp.bottom).offset(4)
        }
    }
}
