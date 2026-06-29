import UIKit
import SnapKit

class AudioEnhancementView: UIView {

    private var isExpanded = true

    // MARK: - Callbacks
    var onGainChanged: ((Float) -> Void)?
    var onEQPresetSelected: ((AudioProcessor.EQPreset) -> Void)?
    var onDRCToggled: ((Bool) -> Void)?
    
    // MARK: - UI
    private let container: UIView = {
        let v = UIView()
        v.backgroundColor = AppColors.surfaceContainer
        v.layer.cornerRadius = 16
        v.layer.borderWidth = 0.5
        v.layer.borderColor = AppColors.borderSubtle.cgColor
        v.clipsToBounds = true
        return v
    }()
    
    private let headerView = UIView()
    private let enhanceIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "chart.bar.fill"))
        iv.tintColor = AppColors.primary
        return iv
    }()
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "enhancement.title".localized
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.textColor = AppColors.textPrimary
        return l
    }()
    private let chevronButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "chevron.up"), for: .normal)
        btn.tintColor = AppColors.textSecondary
        return btn
    }()
    
    // Content
    private let contentStack = UIStackView()
    
    // Gain
    private let gainTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "enhancement.gain".localized
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let gainValueLabel: UILabel = {
        let l = UILabel()
        l.text = "0.0 dB"
        l.font = .monospacedDigitSystemFont(ofSize: 15, weight: .semibold)
        l.textColor = AppColors.textPrimary
        l.textAlignment = .right
        return l
    }()
    private let gainSlider: UISlider = {
        let s = UISlider()
        s.minimumValue = -10
        s.maximumValue = 10
        s.value = 0.0
        s.minimumTrackTintColor = AppColors.primary
        s.maximumTrackTintColor = AppColors.surfaceContainerHigh
        return s
    }()
    
    // EQ Presets
    private let eqTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "enhancement.eq".localized
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let eqStack = UIStackView()
    private var eqButtons: [UIButton] = []
    private var selectedEQ = 2
    
    // Dynamic Range
    private let drcTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "enhancement.drc".localized
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = AppColors.textPrimary
        return l
    }()
    private let drcSubLabel: UILabel = {
        let l = UILabel()
        l.text = "enhancement.drcDesc".localized
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let drcSwitch: UISwitch = {
        let s = UISwitch()
        s.onTintColor = AppColors.primary
        s.isOn = false
        return s
    }()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        addSubview(container)
        container.snp.makeConstraints { $0.edges.equalToSuperview() }
        
        // Header
        container.addSubview(headerView)
        headerView.addSubview(enhanceIcon)
        headerView.addSubview(titleLabel)
        headerView.addSubview(chevronButton)
        
        headerView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(52)
        }
        enhanceIcon.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(20)
        }
        titleLabel.snp.makeConstraints {
            $0.leading.equalTo(enhanceIcon.snp.trailing).offset(8)
            $0.centerY.equalToSuperview()
        }
        chevronButton.snp.makeConstraints {
            $0.trailing.equalToSuperview().offset(-16)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(24)
        }
        chevronButton.addTarget(self, action: #selector(toggleExpand), for: .touchUpInside)
        
        let headerTap = UITapGestureRecognizer(target: self, action: #selector(toggleExpand))
        headerView.addGestureRecognizer(headerTap)
        
        // Content
        contentStack.axis = .vertical
        contentStack.spacing = 16
        container.addSubview(contentStack)
        contentStack.snp.makeConstraints {
            $0.top.equalTo(headerView.snp.bottom).offset(4)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().offset(-16)
        }
        
        // Gain row
        let gainRow = UIView()
        gainRow.addSubview(gainTitleLabel)
        gainRow.addSubview(gainValueLabel)
        gainTitleLabel.snp.makeConstraints { $0.leading.centerY.equalToSuperview() }
        gainValueLabel.snp.makeConstraints { $0.trailing.centerY.equalToSuperview(); $0.height.equalTo(20) }
        gainRow.snp.makeConstraints { $0.height.equalTo(20) }
        contentStack.addArrangedSubview(gainRow)
        
        gainSlider.addTarget(self, action: #selector(gainChanged), for: .valueChanged)
        contentStack.addArrangedSubview(gainSlider)
        
        // EQ
        contentStack.addArrangedSubview(eqTitleLabel)
        eqStack.axis = .horizontal
        eqStack.spacing = 8
        eqStack.distribution = .fillEqually
        
        let presets = ["enhancement.bassBoost".localized, "enhancement.clearVoice".localized, "enhancement.balanced".localized]
        for (i, name) in presets.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(name, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
            btn.layer.cornerRadius = 8
            btn.layer.borderWidth = 1
            btn.tag = i
            btn.addTarget(self, action: #selector(eqSelected(_:)), for: .touchUpInside)
            btn.snp.makeConstraints { $0.height.equalTo(36) }
            eqButtons.append(btn)
            eqStack.addArrangedSubview(btn)
        }
        updateEQSelection()
        contentStack.addArrangedSubview(eqStack)
        
        // DRC
        let drcRow = UIView()
        let drcTextStack = UIStackView(arrangedSubviews: [drcTitleLabel, drcSubLabel])
        drcTextStack.axis = .vertical
        drcTextStack.spacing = 2
        drcRow.addSubview(drcTextStack)
        drcRow.addSubview(drcSwitch)
        drcTextStack.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
            $0.trailing.lessThanOrEqualTo(drcSwitch.snp.leading).offset(-12)
        }
        drcSwitch.snp.makeConstraints {
            $0.trailing.centerY.equalToSuperview()
        }
        drcRow.snp.makeConstraints { $0.height.equalTo(48) }
        contentStack.addArrangedSubview(drcRow)

        // Add DRC switch target
        drcSwitch.addTarget(self, action: #selector(drcSwitchChanged), for: .valueChanged)
    }
    
    // MARK: - Actions
    @objc private func toggleExpand() {
        isExpanded.toggle()
        UIView.animate(withDuration: 0.3) {
            self.contentStack.isHidden = !self.isExpanded
            self.contentStack.alpha = self.isExpanded ? 1 : 0
            let imgName = self.isExpanded ? "chevron.up" : "chevron.down"
            self.chevronButton.setImage(UIImage(systemName: imgName), for: .normal)
            self.superview?.layoutIfNeeded()
        }
    }
    
    @objc private func gainChanged() {
        let val = gainSlider.value
        let sign = val >= 0 ? "+" : ""
        gainValueLabel.text = "\(sign)\(String(format: "%.1f", val)) dB"
        onGainChanged?(val)
    }

    @objc private func eqSelected(_ sender: UIButton) {
        selectedEQ = sender.tag
        updateEQSelection()
        let preset = AudioProcessor.EQPreset(rawValue: selectedEQ) ?? .balanced
        onEQPresetSelected?(preset)
    }

    @objc private func drcSwitchChanged() {
        onDRCToggled?(drcSwitch.isOn)
    }
    
    private func updateEQSelection() {
        for (i, btn) in eqButtons.enumerated() {
            if i == selectedEQ {
                btn.backgroundColor = AppColors.primary.withAlphaComponent(0.2)
                btn.setTitleColor(AppColors.primary, for: .normal)
                btn.layer.borderColor = AppColors.primary.cgColor
            } else {
                btn.backgroundColor = AppColors.surfaceContainerHigh
                btn.setTitleColor(AppColors.textSecondary, for: .normal)
                btn.layer.borderColor = AppColors.borderSubtle.cgColor
            }
        }
    }
}
