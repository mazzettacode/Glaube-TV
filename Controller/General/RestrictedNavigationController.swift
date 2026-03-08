//
//  RestrictedNavigationController.swift
//  GTV
//
//  Created by Javier Mazzetta on 27.09.25.
//

import Foundation
import UIKit

class RestrictedNavigationController: UINavigationController {
    
    // Indica qué orientaciones debe soportar el Navigation Controller (el contenedor principal).
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        // Esto fuerza a que toda la navegación contenida sea Vertical.
        return .portrait
    }
    
    // Opcional, pero bueno para la consistencia
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        return .portrait
    }
}
