import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTabs()
        setupNavigationBarAppearance()
        setupNotifications()
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(languageChanged), name: .languageChanged, object: nil)
    }

    @objc private func languageChanged() {
        // Update tab bar item titles
        guard let viewControllers = viewControllers else { return }
        for (index, vc) in viewControllers.enumerated() {
            switch index {
            case 0:
                vc.tabBarItem.title = "tab.convert".localized
            case 1:
                vc.tabBarItem.title = "tab.library".localized
            case 2:
                vc.tabBarItem.title = "tab.settings".localized
            default:
                break
            }
        }
    }

    private func setupUI() {
        // 配置 TabBar 外观
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemChromeMaterial)

        // 配置选中状态
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: AppColors.primary,
            .font: UIFont.systemFont(ofSize: 10, weight: .medium)
        ]
        appearance.stackedLayoutAppearance.selected.iconColor = AppColors.primary
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes

        // 配置未选中状态
        let unselectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: AppColors.textSecondary,
            .font: UIFont.systemFont(ofSize: 10, weight: .regular)
        ]
        appearance.stackedLayoutAppearance.normal.iconColor = AppColors.textSecondary
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = unselectedAttributes

        // 应用外观配置
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }

        // 设置 tintColor（兼容旧版本）
        tabBar.tintColor = AppColors.primary
        tabBar.unselectedItemTintColor = AppColors.textSecondary
    }
    
    private func setupNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppColors.surfaceContainer
        appearance.titleTextAttributes = [
            .foregroundColor: AppColors.textPrimary,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: AppColors.textPrimary,
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        appearance.shadowColor = .clear
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        if #available(iOS 15.0, *) {
            UINavigationBar.appearance().compactScrollEdgeAppearance = appearance
        }
        UINavigationBar.appearance().tintColor = AppColors.primary
    }

    private func setupTabs() {
        let converterVC = CustomNavigationController(rootViewController: AudioConverterViewController())
        converterVC.tabBarItem = UITabBarItem(title: "tab.convert".localized, image: UIImage(systemName: "arrow.triangle.2.circlepath")?.withRenderingMode(.alwaysTemplate), selectedImage: UIImage(systemName: "arrow.triangle.2.circlepath")?.withRenderingMode(.alwaysTemplate))

        let libraryVC = CustomNavigationController(rootViewController: AudioLibraryViewController())
        libraryVC.tabBarItem = UITabBarItem(title: "tab.library".localized, image: UIImage(systemName: "square.grid.2x2")?.withRenderingMode(.alwaysTemplate), selectedImage: UIImage(systemName: "square.grid.2x2.fill")?.withRenderingMode(.alwaysTemplate))

        let settingsVC = CustomNavigationController(rootViewController: SettingsViewController())
        settingsVC.tabBarItem = UITabBarItem(title: "tab.settings".localized, image: UIImage(systemName: "gearshape")?.withRenderingMode(.alwaysTemplate), selectedImage: UIImage(systemName: "gearshape.fill")?.withRenderingMode(.alwaysTemplate))

        viewControllers = [converterVC, libraryVC, settingsVC]
    }
}
