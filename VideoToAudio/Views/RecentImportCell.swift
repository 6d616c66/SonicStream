import UIKit
import SnapKit

enum ImportStatus {
    case queued
    case done
    case draft
    
    var text: String {
        switch self {
        case .queued: return "QUEUED"
        case .done: return "DONE"
        case .draft: return "DRAFT"
        }
    }
    
    var color: UIColor {
        switch self {
        case .queued: return AppColors.primary
        case .done: return AppColors.success
        case .draft: return AppColors.textSecondary
        }
    }
}

class RecentImportCell: UITableViewCell {
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.surfaceContainer
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 0.5
        view.layer.borderColor = AppColors.borderSubtle.cgColor
        return view
    }()
    
    private let thumbnailView: UIImageView = {
        let iv = UIImageView()
        iv.backgroundColor = AppColors.surfaceContainerHigh
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        return iv
    }()
    
    private let durationBadge: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 10, weight: .semibold)
        l.textColor = .white
        l.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        l.layer.cornerRadius = 4
        l.clipsToBounds = true
        l.textAlignment = .center
        return l
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .white
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()
    
    private let metaLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = AppColors.textSecondary
        return label
    }()
    
    private let statusDot: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 4
        return v
    }()
    
    private let statusLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 10, weight: .semibold)
        return l
    }()
    
    private let moreButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        btn.tintColor = AppColors.textSecondary
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(thumbnailView)
        thumbnailView.addSubview(durationBadge)
        containerView.addSubview(titleLabel)
        containerView.addSubview(metaLabel)
        containerView.addSubview(statusDot)
        containerView.addSubview(statusLabel)
        containerView.addSubview(moreButton)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 4, left: 20, bottom: 4, right: 20))
        }
        
        thumbnailView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview().inset(10)
            make.width.equalTo(80)
            make.height.equalTo(56)
        }
        
        durationBadge.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(4)
            make.bottom.equalToSuperview().offset(-4)
            make.height.equalTo(16)
            make.width.greaterThanOrEqualTo(32)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(thumbnailView.snp.trailing).offset(12)
            make.top.equalToSuperview().offset(14)
            make.trailing.lessThanOrEqualTo(statusDot.snp.leading).offset(-8)
        }
        
        metaLabel.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
        }
        
        statusDot.snp.makeConstraints { make in
            make.trailing.equalTo(statusLabel.snp.leading).offset(-4)
            make.centerY.equalTo(statusLabel)
            make.size.equalTo(8)
        }
        
        statusLabel.snp.makeConstraints { make in
            make.trailing.equalTo(moreButton.snp.leading).offset(-4)
            make.top.equalToSuperview().offset(14)
        }
        
        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
            make.size.equalTo(32)
        }
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    func configure(title: String, meta: String, status: ImportStatus = .done, duration: String? = nil) {
        titleLabel.text = title
        metaLabel.text = meta
        statusDot.backgroundColor = status.color
        statusLabel.text = status.text
        statusLabel.textColor = status.color
        
        if let dur = duration {
            durationBadge.text = " \(dur) "
            durationBadge.isHidden = false
        } else {
            durationBadge.isHidden = true
        }
    }
}
