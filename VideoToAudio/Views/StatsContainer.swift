import UIKit
import SnapKit

class StatsContainer: UIView {

    private let titleLabel = UILabel()
    let valueLabel = UILabel()
    private let unitLabel = UILabel()

    var title: String = "" {
        didSet {
            titleLabel.text = title.uppercased()
        }
    }

    init(title: String, value: String, unit: String, color: UIColor) {
        super.init(frame: .zero)
        setupUI(title: title, value: value, unit: unit, color: color)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupUI(title: String, value: String, unit: String, color: UIColor) {
        backgroundColor = UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 0.7)
        layer.cornerRadius = 16
        
        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = UIColor(red: 0.54, green: 0.56, blue: 0.63, alpha: 1.0)
        addSubview(titleLabel)
        
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 34, weight: .bold)
        valueLabel.textColor = color
        addSubview(valueLabel)
        
        unitLabel.text = unit
        unitLabel.font = .systemFont(ofSize: 15, weight: .regular)
        unitLabel.textColor = UIColor(red: 0.54, green: 0.56, blue: 0.63, alpha: 1.0)
        addSubview(unitLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(16)
        }
        
        valueLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
            make.bottom.equalToSuperview().offset(-16)
        }
        
        unitLabel.snp.makeConstraints { make in
            make.leading.equalTo(valueLabel.snp.trailing).offset(4)
            make.bottom.equalTo(valueLabel.snp.bottom).offset(-4)
        }
    }
}
