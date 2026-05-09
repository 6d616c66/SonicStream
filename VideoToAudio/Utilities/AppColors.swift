//
//  AppColors.swift
//  VideoToAudio
//
//  SonicStream Utility 设计系统颜色定义
//

import UIKit

struct AppColors {
    
    // MARK: - Surface Colors (背景层级)
    
    /// Level 0: 纯黑背景 #000000
    static let surface = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
    
    /// Level 1: 暗板岩色 #1C1C1E (容器背景)
    static let surfaceContainer = UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.0)
    
    /// Level 2: 高对比容器 #2A2A2C
    static let surfaceContainerHigh = UIColor(red: 0.16, green: 0.16, blue: 0.17, alpha: 1.0)
    
    /// Glass Card: 毛玻璃效果容器
    static let glassCard = UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 0.7)
    
    // MARK: - Primary Colors (主色调)
    
    /// Primary Blue: 电光蓝 #007AFF (主操作按钮)
    static let primary = UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1.0)
    
    /// Primary Blue 10% (渐变叠加)
    static let primaryOverlay = UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 0.1)
    
    // MARK: - Accent Colors (强调色)
    
    /// Success Green: 成功状态 #43E555
    static let success = UIColor(red: 0.26, green: 0.89, blue: 0.33, alpha: 1.0)
    
    /// Warning Orange: 警告状态 #FF9F0A
    static let warning = UIColor(red: 1.0, green: 0.62, blue: 0.04, alpha: 1.0)
    
    /// Error Red: 错误状态 #FF453A
    static let error = UIColor(red: 1.0, green: 0.27, blue: 0.23, alpha: 1.0)
    
    // MARK: - Text Colors (文本颜色)
    
    /// Primary Text: 主要文本 #FFFFFF
    static let textPrimary = UIColor.white
    
    /// Secondary Text: 次要文本 #8A8C9F
    static let textSecondary = UIColor(red: 0.54, green: 0.56, blue: 0.63, alpha: 1.0)
    
    /// Tertiary Text: 三级文本 #C2C4D4
    static let textTertiary = UIColor(red: 0.76, green: 0.78, blue: 0.84, alpha: 1.0)
    
    // MARK: - Border Colors (边框颜色)
    
    /// Subtle Border: 微妙边框 (白色 10% 透明度)
    static let borderSubtle = UIColor.white.withAlphaComponent(0.1)
    
    /// Medium Border: 中等边框 (白色 20% 透明度)
    static let borderMedium = UIColor.white.withAlphaComponent(0.2)
    
    // MARK: - Helper Methods
    
    /// 创建自定义颜色
    static func custom(hex: String, alpha: CGFloat = 1.0) -> UIColor {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - UIColor Extension

extension UIColor {
    /// 便捷的十六进制颜色初始化
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}
