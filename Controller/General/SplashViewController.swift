import UIKit

class SplashViewController: UIViewController {

    let logoImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "glaubeTVLogo"))
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.alpha = 0
        // Empezamos un poco más pequeño (0.7) para que el salto sea más notable
        imageView.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)
        return imageView
    }()
    
    // MARK: - CORRECCIÓN DE PANTALLAZO NEGRO
    override func loadView() {
        let tintedView = UIView()
        tintedView.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1.0)
        self.view = tintedView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.addSubview(logoImageView)
        
        let logoSize: CGFloat = traitCollection.horizontalSizeClass == .regular ? 450 : 350
        
        NSLayoutConstraint.activate([
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: logoSize),
            logoImageView.heightAnchor.constraint(equalToConstant: logoSize)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // --- EFECTO AJUSTADO: MÁS RÁPIDO Y DINÁMICO ---
        // Duración reducida a 0.8 para que sea un "pop" instantáneo
        UIView.animate(withDuration: 0.8,
                       delay: 0.1,
                       usingSpringWithDamping: 0.5, // Menos damping = más rebote "jugoso"
                       initialSpringVelocity: 0.8,
                       options: .curveEaseOut,
                       animations: {
            self.logoImageView.alpha = 1
            self.logoImageView.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
        }, completion: { _ in
            
            // Pausa mínima de solo 0.5 segundos para que no se sienta lento
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.showMainScreen()
            }
        })
    }
    
    func showMainScreen() {
        // Crear las vistas para la barra de pestañas
        let inicioVC = InicioViewController()
        let hinarioVC = HinarioViewController()
        let musicVC = MusicViewController()
        let bibleVC = BibleViewController()

        // Controlador de Navegación: HOME
        let inicioNavVC = UINavigationController(rootViewController: inicioVC)
        inicioNavVC.navigationBar.barStyle = .black
        inicioNavVC.navigationBar.tintColor = .white
        inicioNavVC.navigationBar.isHidden = true
        
        // Controlador de Navegación: GESANGBUCH
        let hinarioNavVC = UINavigationController(rootViewController: hinarioVC)
        hinarioNavVC.navigationBar.barStyle = .black
        hinarioNavVC.navigationBar.tintColor = .white
        
        // Controlador de Navegación: MÚSICAS
        let musicNavVC = UINavigationController(rootViewController: musicVC)
        musicNavVC.navigationBar.barStyle = .black
        musicNavVC.navigationBar.tintColor = .white

        // Controlador de Navegación: BIBLIA
        let bibleNavVC = UINavigationController(rootViewController: bibleVC)
        bibleNavVC.navigationBar.barStyle = .black
        bibleNavVC.navigationBar.tintColor = .white

        // Crear el controlador de pestañas
        let mainTabBarController = UITabBarController()
        
        mainTabBarController.viewControllers = [inicioNavVC, hinarioNavVC, musicNavVC, bibleNavVC]
        
        // --- CONFIGURACIÓN DE APARIENCIA DEL TAB BAR ---
        let subtleBlueBackground = UIColor(red: 0.06, green: 0.16, blue: 0.38, alpha: 1.0)
        let selectedColor = UIColor.white
        let unselectedColor = UIColor(white: 1.0, alpha: 0.5)

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = subtleBlueBackground

        appearance.stackedLayoutAppearance.selected.iconColor = selectedColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: selectedColor]
        appearance.stackedLayoutAppearance.normal.iconColor = unselectedColor
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: unselectedColor]
        
        mainTabBarController.tabBar.standardAppearance = appearance
        mainTabBarController.tabBar.scrollEdgeAppearance = appearance
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            mainTabBarController.tabBar.isHidden = false
            appearance.compactInlineLayoutAppearance.selected.iconColor = selectedColor
            appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: selectedColor]
            appearance.compactInlineLayoutAppearance.normal.iconColor = unselectedColor
            appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: unselectedColor]
        }

        // --- CONFIGURACIÓN DE ICONOS DE LOS BOTONES ---
        inicioNavVC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), selectedImage: UIImage(systemName: "house.fill"))
        hinarioNavVC.tabBarItem = UITabBarItem(title: "Gesangbuch", image: UIImage(systemName: "music.note"), selectedImage: UIImage(systemName: "music.note.list"))
        musicNavVC.tabBarItem = UITabBarItem(title: "Mediatehk", image: UIImage(systemName: "play.circle"), selectedImage: UIImage(systemName: "play.circle.fill"))
        bibleNavVC.tabBarItem = UITabBarItem(title: "Bibel", image: UIImage(systemName: "book.closed"), selectedImage: UIImage(systemName: "book.page.fill"))
        
        // Configurar el RootViewController
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window = windowScene.windows.first {
            window.rootViewController = mainTabBarController
            // Transición un poco más rápida (0.4s) para no perder el ritmo
            UIView.transition(with: window, duration: 0.4, options: .transitionCrossDissolve, animations: nil, completion: nil)
        }
    }
}
