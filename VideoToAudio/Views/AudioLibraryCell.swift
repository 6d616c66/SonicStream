import UIKit
import SnapKit

class AudioLibraryCell: UITableViewCell {
    
    private let containerView: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    
    private let iconBgView: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainerHigh
        v.layer.cornerRadius = 12
        return v
    }()
    
    private let iconView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = AppColors.primary
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let statusDot: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.success
        v.layer.cornerRadius = 4
        return v
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.textColor = AppColors.textPrimary
        l.lineBreakMode = .byTruncatingMiddle
        return l
    }()
    
    private let metaLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        l.textColor = AppColors.textSecondary
        return l
    }()
    
    let playButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "play.fill"), for: .normal)
        btn.tintColor = AppColors.textPrimary
        btn.backgroundColor = AppColors.surfaceContainerHigh
        btn.layer.cornerRadius = 16
        return btn
    }()
    
    let shareButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        btn.tintColor = AppColors.textSecondary
        btn.backgroundColor = .clear
        return btn
    }()
    
    // Converting state
    private let convertingLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .semibold)
        l.textColor = AppColors.success
        l.isHidden = true
        return l
    }()
    
    let cancelConvertButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "xmark"), for: .normal)
        btn.tintColor = AppColors.textSecondary
        btn.isHidden = true
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        setupLayout()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupLayout() {
        contentView.addSubview(containerView)
        containerView.addSubview(iconBgView)
        iconBgView.addSubview(iconView)
        containerView.addSubview(statusDot)
        containerView.addSubview(titleLabel)
        containerView.addSubview(metaLabel)
        containerView.addSubview(playButton)
        containerView.addSubview(shareButton)
        containerView.addSubview(convertingLabel)
        containerView.addSubview(cancelConvertButton)
        
        containerView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 20, bottom: 6, right: 20))
        }
        iconBgView.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(48)
        }
        iconView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(22)
        }
        statusDot.snp.makeConstraints {
            $0.leading.equalTo(iconBgView.snp.trailing).offset(12)
            $0.centerY.equalTo(metaLabel)
            $0.size.equalTo(8)
        }
        titleLabel.snp.makeConstraints {
            $0.leading.equalTo(iconBgView.snp.trailing).offset(12)
            $0.top.equalToSuperview().offset(16)
            $0.trailing.lessThanOrEqualTo(playButton.snp.leading).offset(-8)
        }
        metaLabel.snp.makeConstraints {
            $0.leading.equalTo(statusDot.snp.trailing).offset(6)
            $0.top.equalTo(titleLabel.snp.bottom).offset(4)
            $0.bottom.equalToSuperview().offset(-16)
        }
        playButton.snp.makeConstraints {
            $0.trailing.equalTo(shareButton.snp.leading).offset(-8)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(32)
        }
        shareButton.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(32)
        }
        convertingLabel.snp.makeConstraints {
            $0.trailing.equalTo(cancelConvertButton.snp.leading).offset(-8)
            $0.centerY.equalToSuperview()
        }
        cancelConvertButton.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(32)
        }
    }
    
    func configure(title: String, duration: String, date: String, size: String, isConverting: Bool = false, convertProgress: Int = 0) {
        titleLabel.text = title
        
        let icons = ["doc.text.fill", "music.note", "quote.opening", "doc.richtext.fill"]
        iconView.image = UIImage(systemName: icons[abs(title.hashValue) % icons.count])
        
        if isConverting {
            metaLabel.isHidden = true
            statusDot.isHidden = true
            playButton.isHidden = true
            shareButton.isHidden = true
            convertingLabel.isHidden = false
            cancelConvertButton.isHidden = false
            convertingLabel.text = "Converting \(convertProgress)%"
            titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
            titleLabel.textColor = AppColors.textPrimary.withAlphaComponent(0.6)
        } else {
            metaLabel.isHidden = false
            statusDot.isHidden = false
            playButton.isHidden = false
            shareButton.isHidden = false
            convertingLabel.isHidden = true
            cancelConvertButton.isHidden = true
            metaLabel.text = "\(duration)  •  \(date)  •  \(size)"
            titleLabel.textColor = AppColors.textPrimary
        }
    }
}
