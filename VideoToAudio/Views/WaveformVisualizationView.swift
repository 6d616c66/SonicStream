//
//  WaveformVisualizationView.swift
//  VideoToAudio
//
//  音频波形可视化视图
//

import UIKit

class WaveformVisualizationView: UIView {
    
    private var barLayers: [CAShapeLayer] = []
    private let barCount = 16
    private var currentProgress: Float = 0.0 // 初始进度为0
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBars()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateBarFrames()
    }
    
    private func setupBars() {
        // 模拟波形高度（百分比）
        let heights: [CGFloat] = [0.2, 0.4, 0.3, 0.6, 0.8, 0.5, 0.9, 1.0, 0.75, 0.65, 0.45, 0.35, 0.55, 0.25, 0.45, 0.7]
        
        for (index, height) in heights.enumerated() {
            let barLayer = CAShapeLayer()
            barLayer.fillColor = AppColors.primary.withAlphaComponent(0.4).cgColor
            barLayer.cornerRadius = 2
            layer.addSublayer(barLayer)
            barLayers.append(barLayer)
            
            // 存储高度百分比
            barLayer.setValue(height, forKey: "heightPercent")
            barLayer.setValue(index, forKey: "index")
        }
        
        updateActiveState()
    }
    
    private func updateBarFrames() {
        guard !barLayers.isEmpty else { return }
        
        let totalWidth = bounds.width
        let barWidth: CGFloat = 4
        let spacing: CGFloat = 3
        let totalBarWidth = CGFloat(barCount) * barWidth + CGFloat(barCount - 1) * spacing
        let startX = (totalWidth - totalBarWidth) / 2
        
        for (index, barLayer) in barLayers.enumerated() {
            guard let heightPercent = barLayer.value(forKey: "heightPercent") as? CGFloat else { continue }
            
            let x = startX + CGFloat(index) * (barWidth + spacing)
            let barHeight = bounds.height * heightPercent
            let y = (bounds.height - barHeight) / 2
            
            let path = UIBezierPath(roundedRect: CGRect(x: x, y: y, width: barWidth, height: barHeight),
                                   cornerRadius: 2)
            barLayer.path = path.cgPath
        }
    }
    
    func updateProgress(_ progress: Float) {
        currentProgress = progress
        updateActiveState()
    }
    
    private func updateActiveState() {
        let activeCount = Int(Float(barCount) * currentProgress)

        for (index, barLayer) in barLayers.enumerated() {
            let isActive = index < activeCount

            CATransaction.begin()
            CATransaction.setAnimationDuration(0.1)
            if isActive {
                barLayer.fillColor = AppColors.primary.cgColor
                barLayer.shadowColor = AppColors.primary.cgColor
                barLayer.shadowOpacity = 0.6
                barLayer.shadowRadius = 4
                barLayer.shadowOffset = .zero
            } else {
                barLayer.fillColor = AppColors.primary.withAlphaComponent(0.4).cgColor
                barLayer.shadowOpacity = 0
            }
            CATransaction.commit()
        }
    }
    
    func startAnimation() {
        // 可以添加动画效果，比如波形跳动
        for (index, barLayer) in barLayers.enumerated() {
            let animation = CABasicAnimation(keyPath: "transform.scale.y")
            animation.fromValue = 1.0
            animation.toValue = 1.2
            animation.duration = 0.5
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.beginTime = CACurrentMediaTime() + Double(index) * 0.05
            barLayer.add(animation, forKey: "pulse")
        }
    }
    
    func stopAnimation() {
        barLayers.forEach { $0.removeAllAnimations() }
    }
}
