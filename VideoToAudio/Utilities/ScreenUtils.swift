//
//  ScreenUtils.swift
//  VideoToAudio
//
//  屏幕尺寸和安全区工具类
//

import UIKit

class ScreenUtils {

    // MARK: - Screen Size

    static var width: CGFloat {
        return UIScreen.main.bounds.width
    }

    static var height: CGFloat {
        return UIScreen.main.bounds.height
    }

    // MARK: - Safe Area

    static var safeAreaTop: CGFloat {
        guard let window = UIApplication.shared.windows.first else { return 0 }
        return window.safeAreaInsets.top
    }

    static var safeAreaBottom: CGFloat {
        guard let window = UIApplication.shared.windows.first else { return 0 }
        return window.safeAreaInsets.bottom
    }

    // MARK: - Status Bar

    static var statusBarHeight: CGFloat {
        return UIApplication.shared.statusBarFrame.height
    }

    static var statusBarHeightWithSafeArea: CGFloat {
        return statusBarHeight + safeAreaTop
    }

    // MARK: - Navigation Bar

    static var navigationBarHeight: CGFloat {
        return UINavigationController().navigationBar.frame.height
    }

    static var navigationBarHeightWithSafeArea: CGFloat {
        return navigationBarHeight + safeAreaTop
    }

    // MARK: - Tab Bar

    static var tabBarHeight: CGFloat {
        return UITabBarController().tabBar.frame.height
    }

    static var tabBarHeightWithSafeArea: CGFloat {
        return tabBarHeight + safeAreaBottom
    }

    // MARK: - Combined Heights

    static var topBarHeight: CGFloat {
        return statusBarHeight + navigationBarHeight
    }

    static var bottomBarHeight: CGFloat {
        return tabBarHeight
    }
}
