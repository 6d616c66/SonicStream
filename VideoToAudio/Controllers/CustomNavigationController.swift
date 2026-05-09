//
//  CustomNavigationController.swift
//  VideoToAudio
//
//  自定义导航控制器 - 根VC隐藏导航栏，二级VC显示导航栏
//

import UIKit

class CustomNavigationController: UINavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        // 初始隐藏导航栏（根VC）
        setNavigationBarHidden(true, animated: false)
    }

    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        // 如果当前是根VC，则显示导航栏
        if viewControllers.first == nil {
            setNavigationBarHidden(false, animated: false)
        }
        super.pushViewController(viewController, animated: animated)
    }

    func showRootViewController() {
        // 返回根VC并隐藏导航栏
        popToRootViewController(animated: true)
        setNavigationBarHidden(true, animated: true)
    }
}

extension CustomNavigationController: UINavigationControllerDelegate {
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        // 如果返回到根VC，则隐藏导航栏
        if viewControllers.first == viewController {
            setNavigationBarHidden(true, animated: false)
        } else {
            setNavigationBarHidden(false, animated: false)
        }
    }
}
