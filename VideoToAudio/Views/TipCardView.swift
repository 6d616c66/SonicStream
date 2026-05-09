import UIKit
import SnapKit

class TipCardView: UIView {
    
    private let container: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.clipsToBounds = true
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        return v
    }()
    
    private let bgImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.alpha = 0.3
        iv.image = UIImage(systemName: "headphones")
        iv.tintColor = AppColors.primary.withAlphaComponent(0.2)
        return iv
    }()
    
    private let tagLabel: UILabel = {
        let l = UILabel()
        l.text = "SONICSTREAM TIP"
        l.font = .systemFont(ofSize: 12, weight: .bold)
        l.textColor = AppColors.primary
        return l
    }()
    
    private let tipLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = AppColors.textPrimary
        l.numberOfLines = 2
        return l
    }()
    
    init(tip: String) {
        super.init(frame: .zero)
        tipLabel.text = tip
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        addSubview(container)
        container.addSubview(bgImageView)
        container.addSubview(tagLabel)
        container.addSubview(tipLabel)
        
        container.snp.makeConstraints { $0.edges.equalToSuperview() }
        bgImageView.snp.makeConstraints {
            $0.trailing.top.bottom.equalToSuperview()
            $0.width.equalToSuperview().multipliedBy(0.4)
        }
        tagLabel.snp.makeConstraints {
            $0.top.leading.equalToSuperview().offset(16)
        }
        tipLabel.snp.makeConstraints {
            $0.top.equalTo(tagLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
            $0.trailing.equalToSuperview().offset(-80)
            $0.bottom.equalToSuperview().offset(-16)
        }
    }
}
