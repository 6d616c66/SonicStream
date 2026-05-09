import UIKit
import SnapKit

// 按照 SonicStream Utility 设计系统实现的通用卡片组件
class FileCardView: UIView {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textColor = .white
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor(red: 0.76, green: 0.78, blue: 0.84, alpha: 1.0)
        return label
    }()
    
    init(title: String, subtitle: String) {
        super.init(frame: .zero)
        setupUI(title: title, subtitle: subtitle)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    func configure(title: String, subtitle: String) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
    }

    private func setupUI(title: String, subtitle: String) {
        backgroundColor = UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0) // surface-container
        layer.cornerRadius = 16 // lg radius
        
        configure(title: title, subtitle: subtitle)
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        addSubview(stackView)
        
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
    }
}
