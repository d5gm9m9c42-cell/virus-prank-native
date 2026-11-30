import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = ViewController()
        window.makeKeyAndVisible()
        self.window = window

        // 全局隐藏状态栏（时间/信号/电量）—— 双保险
        UIApplication.shared.isStatusBarHidden = true
        return true
    }

    // App 重新激活时也强制隐藏状态栏
    func applicationDidBecomeActive(_ application: UIApplication) {
        UIApplication.shared.isStatusBarHidden = true
    }
}
