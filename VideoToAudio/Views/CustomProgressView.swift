import UIKit
import SnapKit

// 按照 SonicStream Utility 设计系统实现的进度条组件
class CustomProgressView: UIView {
    
    private let trackView = UIView()
    private let progressView = UIView()
    
    var progress: Float = 0 {
        didSet {
            updateProgress()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        trackView.backgroundColor = UIColor(red: 0.21, green: 0.21, blue: 0.23, alpha: 1.0) // surface-container-low
        trackView.layer.cornerRadius = 4
        addSubview(trackView)
        
        progressView.backgroundColor = UIColor(red: 0.29, green: 0.56, blue: 1.0, alpha: 1.0) // Primary Container
        progressView.layer.cornerRadius = 4
        addSubview(progressView)
        
        trackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(8)
        }
        
        progressView.snp.makeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0)
        }
    }
    
    private func updateProgress() {
        progressView.snp.remakeConstraints { make in
            make.leading.top.bottom.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(CGFloat(progress))
        }
        UIView.animate(withDuration: 0.3) {
            self.layoutIfNeeded()
        }
    }
}
