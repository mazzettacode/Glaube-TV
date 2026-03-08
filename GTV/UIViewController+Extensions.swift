import UIKit

extension UIViewController {
    func setupGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        let topColor = UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1.0).cgColor
        let bottomColor = UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1.0).cgColor
        gradientLayer.colors = [topColor, bottomColor]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
}
