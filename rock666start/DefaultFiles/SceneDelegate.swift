import UIKit
import ApphudSDK

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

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

        Apphud.start(apiKey: "")
        let idfv = UIDevice.current.identifierForVendor?.uuidString ?? ""
        Apphud.setDeviceIdentifiers(idfa: nil, idfv: idfv)

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .dark
        window.backgroundColor = BasePalitColors.background

        let splashVC = SplashViewController()
        splashVC.onFinish = { [weak self] in
            self?.showMainFlow()
        }

        window.rootViewController = splashVC
        window.makeKeyAndVisible()
        self.window = window
    }

    private func showMainFlow() {
        guard let window = window else { return }

        let firstNav = makeNav(
            root: StoryIESVC(),
            title: "",
            image: "flame",
            selectedImage: "flame.fill"
        )

        let secondNav = makeNav(
            root: BaseGridVC(),
            title: "",
            image: "bolt",
            selectedImage: "bolt.fill"
        )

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

        let sixthNav = makeNav(
            root: SettingsVC(),
            title: "",
            image: "gearshape",
            selectedImage: "gearshape.fill"
        )

        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [
            firstNav,
            secondNav,
            thirdNav,
            fourthNav,
            sixthNav
        ]

        tabBarController.tabBar.tintColor = .systemPink
        tabBarController.tabBar.barTintColor = BasePalitColors.background
        tabBarController.tabBar.isTranslucent = false

        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
            window.rootViewController = tabBarController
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
