import UIKit
import CoreData
import UserNotifications
import AVFoundation // ✅ Necesario para la sesión de audio

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    var pendingNotificationVerseIndex: Int?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // ==========================================================
        // ✅ INICIO: CONFIGURACIÓN DE AUDIO PERSISTENTE
        // ==========================================================
        let audioSession = AVAudioSession.sharedInstance()
        do {
            // CAMBIO CLAVE: Añadimos .mixWithOthers para evitar que el cambio de contexto
            // en el TabBar o pequeñas interrupciones del sistema corten el flujo.
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
            try audioSession.setActive(true)
            
            // Registramos la app para recibir comandos (Play/Pause/Next) desde el sistema
            application.beginReceivingRemoteControlEvents()
            print("[AUDIO] Sesión de audio configurada para persistencia")
        } catch {
            print("[AUDIO] Error al configurar la sesión: \(error)")
        }
        // ==========================================================
        // 🛑 FIN: CONFIGURACIÓN DE AUDIO
        // ==========================================================

        // --- Configuración de Notificaciones ---
        UNUserNotificationCenter.current().delegate = self
        
        if let notificationResponse = launchOptions?[.remoteNotification] as? [AnyHashable: Any],
           let verseIndex = notificationResponse["dailyVerseId"] as? Int {
            pendingNotificationVerseIndex = verseIndex
        }
        
        // --- Configuración Global de TabBar ---
        setupTabBarAppearance()

        return true
    }

    // Estilo de la TabBar centralizado
    private func setupTabBarAppearance() {
        // Usamos el azul oscuro profundo que definimos para el mini reproductor
        let DARK_BLUE_COLOR = UIColor(red: 0.05, green: 0.10, blue: 0.25, alpha: 1.0)

        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = DARK_BLUE_COLOR
            appearance.shadowColor = .clear
            
            // Colores de los estados
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(white: 1.0, alpha: 0.5)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(white: 1.0, alpha: 0.5)]
            appearance.stackedLayoutAppearance.selected.iconColor = .white
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.white]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        } else {
            UITabBar.appearance().barTintColor = DARK_BLUE_COLOR
            UITabBar.appearance().unselectedItemTintColor = UIColor(white: 1.0, alpha: 0.5)
            UITabBar.appearance().tintColor = .white
            UITabBar.appearance().barStyle = .black
        }
    }

    // MARK: - Core Data stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "GTV")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}
