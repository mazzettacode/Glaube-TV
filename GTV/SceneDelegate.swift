import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    
    // ✅ CLAVE: Definimos los controladores como propiedades de la clase.
    // Al hacerlo así, se crean una sola vez y se mantienen vivos siempre.
    private let inicioVC = InicioViewController()
    private let hinarioVC = HinarioViewController()
    private let musicVC = MusicViewController() // Tu controlador de música persistente
    private let bibliaVC = BibleViewController()

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let splashVC = SplashViewController()
        window.rootViewController = splashVC
        self.window = window
        window.makeKeyAndVisible()
    }

    func transitionToMainApp() {
        guard let window = self.window else { return }

        // 1. Envolvemos las instancias fijas en sus respectivos NavigationControllers
        let nav1 = RestrictedNavigationController(rootViewController: inicioVC)
        let nav2 = UINavigationController(rootViewController: hinarioVC)
        let nav3 = UINavigationController(rootViewController: musicVC)
        let nav4 = UINavigationController(rootViewController: bibliaVC)

        // 2. Configuración de los botones (TabBarItems)
        nav1.tabBarItem = UITabBarItem(title: "Inicio", image: UIImage(systemName: "house.fill"), tag: 0)
        nav2.tabBarItem = UITabBarItem(title: "Himnario", image: UIImage(systemName: "book.closed.fill"), tag: 1)
        nav3.tabBarItem = UITabBarItem(title: "Música", image: UIImage(systemName: "music.note.list"), tag: 2)
        nav4.tabBarItem = UITabBarItem(title: "Biblia", image: UIImage(systemName: "scroll.fill"), tag: 3)

        // 3. Crear el TabBarController
        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [nav1, nav2, nav3, nav4]

        // 4. Estética del TabBar (Azul oscuro profundo)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.05, green: 0.10, blue: 0.25, alpha: 1.0)
        
        tabBarController.tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBarController.tabBar.scrollEdgeAppearance = appearance
        }
        tabBarController.tabBar.tintColor = .white
        tabBarController.tabBar.unselectedItemTintColor = UIColor.white.withAlphaComponent(0.5)

        // 5. Transición fluida
        UIView.transition(with: window,
                          duration: 0.5,
                          options: .transitionCrossDissolve,
                          animations: {
                              window.rootViewController = tabBarController
                          },
                          completion: nil)
    }
}
