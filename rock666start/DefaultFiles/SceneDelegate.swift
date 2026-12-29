import UIKit
import ApphudSDK

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    private enum StorageKeys {
        static let hasCompletedOnboarding = "has_completed_onboarding"
    }

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let _ = AppHudAdapter.shared

        Task {
            let _ = await BackendService.shared.fetchBaseData()
        }

        Apphud.start(apiKey: "appstr_dRyY16ZG84fDvqFkYWmaCbRK4w6MaA9NArf")
        let idfv = UIDevice.current.identifierForVendor?.uuidString ?? ""
        Apphud.setDeviceIdentifiers(idfa: nil, idfv: idfv)

        let hasCompletedOnboarding = UserDefaults.standard.bool(
            forKey: StorageKeys.hasCompletedOnboarding
        )

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .dark
        window.backgroundColor = BasePalitColors.background

        let splashVC = SplashViewController(waitForBackendData: !hasCompletedOnboarding)
        splashVC.onFinish = { [weak self] in
            self?.routeAfterSplash()
        }

        window.rootViewController = splashVC
        window.makeKeyAndVisible()
        self.window = window
    }

    private func routeAfterSplash() {
        let hasCompletedOnboarding = UserDefaults.standard.bool(
            forKey: StorageKeys.hasCompletedOnboarding
        )

        if hasCompletedOnboarding {
            showMainFlow()
        } else {
            showOnboardingFlow()
        }
    }

    private func showOnboardingFlow() {
        guard let window = window else { return }

        let onboardingVC = OnboardingVC()
        onboardingVC.onbordingFinishedHandler = { [weak self] in
            UserDefaults.standard.set(true, forKey: StorageKeys.hasCompletedOnboarding)
            self?.showMainFlow()
        }

        setRootViewController(onboardingVC, in: window)
    }

    private func showMainFlow() {
        guard let window = window else { return }

        let thirdNav = makeNav(
            root: HomeViewController(),
            title: "",
            image: "square.grid.2x2",
            selectedImage: "square.grid.2x2.fill"
        )

        let fourthNav = makeNav(
            root: InstChatListViewController(),
            title: "",
            image: "message",
            selectedImage: "message.fill"
        )

        let secondNav = makeNav(
            root: BaseGridVC(),
            title: "",
            image: "bolt",
            selectedImage: "bolt.fill"
        )

        let sixthNav = makeNav(
            root: SettingsVC(),
            title: "",
            image: "gearshape",
            selectedImage: "gearshape.fill"
        )

        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [
            thirdNav,
            fourthNav,
            secondNav,
            sixthNav
        ]

        tabBarController.tabBar.tintColor = .systemPink
        tabBarController.tabBar.barTintColor = BasePalitColors.background
        tabBarController.tabBar.isTranslucent = false

        setRootViewController(tabBarController, in: window)
    }

    private func setRootViewController(_ viewController: UIViewController, in window: UIWindow) {
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
            window.rootViewController = viewController
        }
    }

    private func makeNav(
        root: UIViewController,
        title: String,
        image: String,
        selectedImage: String
    ) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: image),
            selectedImage: UIImage(systemName: selectedImage)
        )
        return nav
    }
}
