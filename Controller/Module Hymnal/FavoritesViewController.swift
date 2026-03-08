import UIKit

class FavoritesViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

// NOTA CLAVE: La estructura 'Song' DEBE estar definida SÓLO en Song.swift.

 // MARK: - Constantes para la celda tipo tarjeta
 private let WrapperViewTag = 100
 private let textLabelTag = 101
private let starImageViewTag = 102

// MARK: - Propiedades

private var allSongs: [Song] = [] // Lista completa de himnos (cargada internamente)
private var favoriteSongs: [Song] = [] // Lista de himnos favoritos (filtrada)

 // Título "Favoritos" con el mismo estilo que "Gesangbuch"
private let titleLabel: UILabel = {
let label = UILabel()
label.text = "Favoriten"
label.font = UIFont.systemFont(ofSize: 28, weight: .heavy) // Fuente más grande y negrita
label.textColor = .white // Blanco
label.textAlignment = .center // Centrado
label.translatesAutoresizingMaskIntoConstraints = false
    
    // *** MODIFICACIÓN: Efecto de sombreado sutil (Similar a Gesangbuch) ***
    label.layer.shadowColor = UIColor.black.cgColor // Color de la sombra
    label.layer.shadowOpacity = 0.8 // Opacidad
    label.layer.shadowOffset = CGSize(width: 1, height: 1) // Desplazamiento mínimo
    label.layer.shadowRadius = 2.0 // Desenfoque suave
    label.layer.masksToBounds = false // Es crucial para que la sombra se vea

// *** ESTADO INICIAL PARA LA ANIMACIÓN: Invisible y ligeramente desplazado ***
label.alpha = 0
label.transform = CGAffineTransform(translationX: 0, y: 20)

return label
}()

private let tableView: UITableView = {
let tableView = UITableView()
tableView.translatesAutoresizingMaskIntoConstraints = false
tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
tableView.backgroundColor = .clear
tableView.tableFooterView = UIView()
tableView.separatorStyle = .none // Desactivar separador por defecto
tableView.rowHeight = 65.0 // Altura de fila para la tarjeta

// *** ESTADO INICIAL PARA LA ANIMACIÓN: Invisible y ligeramente desplazado ***
tableView.alpha = 0
tableView.transform = CGAffineTransform(translationX: 0, y: 20)

return tableView
}()

private let emptyStateLabel: UILabel = {
let label = UILabel()
label.text = "Sie haben noch keine Lieblingshymnen!\nTippen Sie auf den Stern einer beliebigen Hymne, um sie hier zu speichern."
label.textColor = .lightGray
label.numberOfLines = 0
label.textAlignment = .center
label.translatesAutoresizingMaskIntoConstraints = false
label.isHidden = true // Se muestra solo cuando favoriteSongs está vacío
return label
}()

// MARK: - Ciclo de vida de la vista

override func viewDidLoad() {
 super.viewDidLoad()
// Requiere UIViewController+Extensions.swift
setupGradientBackground()
loadAllSongs() // Cargar todos los himnos una sola vez
setupLayout()

tableView.dataSource = self
 tableView.delegate = self
}

override func viewWillAppear(_ animated: Bool) {
super.viewWillAppear(animated)
// Esto garantiza que la lista se actualice cada vez que el usuario regresa,
// reflejando los cambios de favoritos en tiempo real.
loadFavoriteSongs()
tableView.reloadData()
}

// *** FUNCIÓN CLAVE 1: Animación de entrada escalonada (Staggered Fade-in) ***
override func viewDidAppear(_ animated: Bool) {
super.viewDidAppear(animated)

let duration: TimeInterval = 0.6 // Duración de cada animación
let initialDelay: TimeInterval = 0.1 // Pequeño retraso inicial
let stagger: TimeInterval = 0.15 // Tiempo de retraso entre elementos
let springDamping: CGFloat = 0.8 // Efecto de rebote

// 1. Título
UIView.animate(withDuration: duration, delay: initialDelay, usingSpringWithDamping: springDamping, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
self.titleLabel.alpha = 1
self.titleLabel.transform = .identity // Vuelve a su posición original
}, completion: nil)

// 2. Tabla de himnos
UIView.animate(withDuration: duration, delay: initialDelay + stagger, usingSpringWithDamping: springDamping, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
self.tableView.alpha = 1
self.tableView.transform = .identity
}, completion: nil)
}

// *** FUNCIÓN CLAVE 2: Resetear el estado para que la animación se repita ***
override func viewWillDisappear(_ animated: Bool) {
super.viewWillDisappear(animated)

let resetTransform = CGAffineTransform(translationX: 0, y: 20)
// Restablece el alpha y la posición inicial
self.titleLabel.alpha = 0
self.titleLabel.transform = resetTransform
self.tableView.alpha = 0
self.tableView.transform = resetTransform
}

// MARK: - Métodos de configuración

private func setupLayout() {
// Aseguramos que la barra de navegación no sea grande y sea transparente
navigationController?.navigationBar.prefersLargeTitles = false
navigationController?.navigationBar.isTranslucent = true
navigationController?.navigationBar.tintColor = .white

view.addSubview(titleLabel)
 view.addSubview(tableView)
 view.addSubview(emptyStateLabel)

let safeArea = view.safeAreaLayoutGuide

NSLayoutConstraint.activate([
// Título (Centrado y blanco)
titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 5),
titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

// Tabla de himnos
tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
 tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

// Etiqueta de estado vacío
emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
])
}

private func loadAllSongs() {
guard let url = Bundle.main.url(forResource: "songs", withExtension: "json") else {
 print("Error: No se encontró el archivo songs.json")
return
}

do {
let data = try Data(contentsOf: url)
let decoder = JSONDecoder()
allSongs = try decoder.decode([Song].self, from: data)
} catch {
print("Error al decodificar canciones: \(error)")
}
}

private func loadFavoriteSongs() {
let favoritesIndex = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
// Filtramos la lista completa para obtener solo los favoritos
favoriteSongs = allSongs.filter { favoritesIndex.contains($0.index) }

// Mostrar u ocultar el mensaje de estado vacío
emptyStateLabel.isHidden = !favoriteSongs.isEmpty
}

// Función auxiliar para verificar si una canción es favorita (siempre true en esta vista)
private func isSongFavorite(songIndex: Int) -> Bool {
let favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
 return favorites.contains(songIndex)
}

// MARK: - Métodos de UITableViewDataSource

func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
 return favoriteSongs.count
}

func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
 let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
let song = favoriteSongs[indexPath.row]

// --- INICIO DE LA IMPLEMENTACIÓN DE TARJETA (CARD VIEW) ---

// 1. Limpieza y preparación de la celda
cell.backgroundColor = .clear
cell.contentView.backgroundColor = .clear
cell.selectionStyle = .none // Importante para usar los métodos de highlight/unhighlight

// Limpiar cualquier subview anterior que no sea la tarjeta
cell.contentView.subviews.filter({ $0.tag == WrapperViewTag || $0.tag == textLabelTag || $0.tag == starImageViewTag }).forEach { $0.removeFromSuperview() }

// 2. Configurar la vista Wrapper/Card
let wrapperView: UIView
if let existingWrapper = cell.contentView.viewWithTag(WrapperViewTag) {
wrapperView = existingWrapper
} else {
wrapperView = UIView()
 wrapperView.tag = WrapperViewTag
wrapperView.backgroundColor = .clear

// Borde blanco con 50% de transparencia (el efecto que pediste)
let subtleWhite = UIColor.white.withAlphaComponent(0.5)
wrapperView.layer.borderColor = subtleWhite.cgColor
wrapperView.layer.borderWidth = 1.0

wrapperView.layer.cornerRadius = 18
wrapperView.clipsToBounds = true
wrapperView.translatesAutoresizingMaskIntoConstraints = false
cell.contentView.addSubview(wrapperView)

// Restricciones con margen para la separación
NSLayoutConstraint.activate([
wrapperView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 5),
wrapperView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -5),
wrapperView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 20),
wrapperView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -20)
])

// Añadir Sombra sutil
wrapperView.layer.shadowColor = UIColor.black.cgColor
wrapperView.layer.shadowOpacity = 0.3
wrapperView.layer.shadowOffset = CGSize(width: 0, height: 2)
wrapperView.layer.shadowRadius = 4
wrapperView.layer.masksToBounds = false
}

// 3. Configurar el Título (Label)
let songTitleLabel: UILabel
if let existingLabel = wrapperView.viewWithTag(textLabelTag) as? UILabel {
songTitleLabel = existingLabel
} else {
songTitleLabel = UILabel()
songTitleLabel.tag = textLabelTag
songTitleLabel.textColor = .white
songTitleLabel.translatesAutoresizingMaskIntoConstraints = false
wrapperView.addSubview(songTitleLabel)

// Restricciones del texto dentro del wrapper
NSLayoutConstraint.activate([
songTitleLabel.leadingAnchor.constraint(equalTo: wrapperView.leadingAnchor, constant: 15),
songTitleLabel.trailingAnchor.constraint(equalTo: wrapperView.trailingAnchor, constant: -50),
songTitleLabel.centerYAnchor.constraint(equalTo: wrapperView.centerYAnchor)
])
}

// Fuente más gruesa (Bold) y formato del texto sin punto y con espacios
songTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
songTitleLabel.text = "\(song.index)   \(song.name)"

// 4. Configurar la Estrella (ImageView)
var starImageView: UIImageView
if let existingStar = wrapperView.viewWithTag(starImageViewTag) as? UIImageView {
starImageView = existingStar
} else {
starImageView = UIImageView()
starImageView.tag = starImageViewTag
starImageView.tintColor = .systemYellow
starImageView.contentMode = .scaleAspectFit
starImageView.translatesAutoresizingMaskIntoConstraints = false
wrapperView.addSubview(starImageView)

// Restricciones de la estrella dentro del wrapper
NSLayoutConstraint.activate([
starImageView.trailingAnchor.constraint(equalTo: wrapperView.trailingAnchor, constant: -15),
starImageView.centerYAnchor.constraint(equalTo: wrapperView.centerYAnchor),
starImageView.widthAnchor.constraint(equalToConstant: 20),
starImageView.heightAnchor.constraint(equalToConstant: 20)
])
}

// En la vista de favoritos, la estrella siempre debe estar visible
starImageView.isHidden = false
starImageView.image = UIImage(systemName: "star.fill")

// Limpiar los elementos originales de la celda que ya no se usan
cell.textLabel?.isHidden = true
cell.accessoryView = nil

// --- FIN DE LA IMPLEMENTACIÓN DE TARJETA (CARD VIEW) ---

return cell
}
    
    // MARK: - Efecto de Pulsación
    
    // Aplica el efecto de "presión" al iniciar el toque
    func tableView(_ tableView: UITableView, didHighlightRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath),
           let wrapperView = cell.contentView.viewWithTag(WrapperViewTag) {
            
            UIView.animate(withDuration: 0.15, delay: 0, options: [.curveEaseOut], animations: {
                // Reducir ligeramente el tamaño (efecto de "presión")
                wrapperView.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
                
                // Fondo semi-transparente para feedback visual
                wrapperView.backgroundColor = UIColor(white: 1.0, alpha: 0.1)
            }, completion: nil)
        }
    }
    
    // Revierte el efecto de "presión" al soltar o deslizar el dedo
    func tableView(_ tableView: UITableView, didUnhighlightRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath),
           let wrapperView = cell.contentView.viewWithTag(WrapperViewTag) {
            
            UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseOut], animations: {
                // Restaurar tamaño y color original
                wrapperView.transform = .identity
                wrapperView.backgroundColor = .clear
            }, completion: nil)
        }
    }

// MARK: - Métodos de UITableViewDelegate

func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
let selectedSong = favoriteSongs[indexPath.row]
let detailVC = SongDetailViewController()
detailVC.song = selectedSong
navigationController?.pushViewController(detailVC, animated: true)

// Deseleccionar inmediatamente para evitar que la celda quede seleccionada
tableView.deselectRow(at: indexPath, animated: true)
}

// Implementar swipe-to-delete (opcional pero muy útil en Favoritos)
func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
let deleteAction = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] (_, _, completionHandler) in
guard let self = self else { return }
let songToRemove = self.favoriteSongs[indexPath.row]

// 1. Quitar de UserDefaults
var favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
if let indexToRemove = favorites.firstIndex(of: songToRemove.index) {
favorites.remove(at: indexToRemove)
UserDefaults.standard.set(favorites, forKey: "favoriteSongs")
}

// 2. Recargar datos y actualizar UI
self.loadFavoriteSongs()

// Eliminamos la fila de la tabla después de actualizar el modelo
tableView.deleteRows(at: [indexPath], with: .fade)

// 3. Notificar a HinarioViewController para que quite la estrella
self.navigationController?.tabBarController?.viewControllers?.forEach { vc in
if let nav = vc as? UINavigationController,
let hinarioVC = nav.viewControllers.first(where: { $0 is HinarioViewController }) as? HinarioViewController {
// *** CAMBIO CLAVE: Llama al nuevo método público del HinarioVC ***
hinarioVC.refreshFavoritesStatus()
}
}

completionHandler(true)
}

deleteAction.image = UIImage(systemName: "trash.fill")
deleteAction.backgroundColor = UIColor.systemRed.withAlphaComponent(0.8) // Color de borrado con transparencia

let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
configuration.performsFirstActionWithFullSwipe = true // Permite deslizar completamente para borrar
 return configuration
}
}
