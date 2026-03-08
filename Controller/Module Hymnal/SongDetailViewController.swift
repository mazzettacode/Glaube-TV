import UIKit

class SongDetailViewController: UIViewController {

    // MARK: - Propiedades
    var song: Song?
    private var isFavorite: Bool = false
    private var currentFontSize: CGFloat = 18.0
    private let minFontSize: CGFloat = 14.0
    private let maxFontSize: CGFloat = 24.0

    // Etiqueta titleLabel REINTRODUCIDA para el título centrado
    private let titleLabel: UILabel = {
        let label = UILabel()
        // TÍTULO GRANDE DENTRO DE LA VISTA: CAMBIADO A 18pt, Bold, Blanco
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold) // <--- CAMBIO AQUÍ A 18pt
        label.textColor = .white
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let lyricsTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 18)
        textView.textColor = .white
        textView.backgroundColor = .clear
        textView.isEditable = false
        // LETRAS - Alineadas a la izquierda
        textView.textAlignment = .left
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    // MARK: - Ciclo de vida de la vista
    override func viewDidLoad() {
        super.viewDidLoad()
        // Requiere UIViewController+Extensions.swift
        setupGradientBackground()
        setupLayout()
        
        if let song = song {
            // El título de la barra de navegación se deja vacío para que no aparezca el título.
            self.title = ""
            
            // El título de la canción se establece en la etiqueta reintroducida
            titleLabel.text = song.name
            lyricsTextView.text = song.lyrics
            
            // 3. Inicializa el estado de favorito
            isFavorite = isSongFavorite(songIndex: song.index)
            // 4. Configura los botones de navegación (incluyendo la estrella)
            setupNavigationButtons()
        }
    }
    
    // El método viewWillAppear para configurar el título de la barra de navegación ha sido ELIMINADO
    // ya que el título de la barra de navegación ya no se usa.
    
    // MARK: - Métodos de configuración
    private func setupLayout() {
        // 1. RE-AÑADIR el titleLabel a la vista
        view.addSubview(titleLabel)
        view.addSubview(lyricsTextView)
        
        _ = view.safeAreaLayoutGuide
        
        NSLayoutConstraint.activate([
            // Restricciones para el título centrado (ahora debajo de la barra de navegación)
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // La caja de texto comienza debajo del título
            lyricsTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            lyricsTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            lyricsTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            lyricsTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupNavigationButtons() {
        // 1. Botón de Favorito (Estrella)
        let favoriteImageName = isFavorite ? "star.fill" : "star"
        let favoriteButton = UIBarButtonItem(image: UIImage(systemName: favoriteImageName), style: .plain, target: self, action: #selector(favoriteButtonTapped))
        favoriteButton.tintColor = .systemYellow

        // --- Botones 'A' Pegados y Bold (Usando UIStackView en CustomView) ---
        
        // 2. Botón para Reducir Fuente (A más pequeña)
        let decreaseCustomButton = UIButton(type: .system)
        decreaseCustomButton.setTitle("A", for: .normal)
        // Fuente Bold y tamaño más pequeño para indicar "disminuir"
        decreaseCustomButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        decreaseCustomButton.setTitleColor(.white, for: .normal)
        decreaseCustomButton.addTarget(self, action: #selector(decreaseFontSize), for: .touchUpInside)
        // Ajuste de insets para que visualmente se pegue al siguiente botón
        decreaseCustomButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
        decreaseCustomButton.sizeToFit()

        // 3. Botón para Aumentar Fuente (A más grande)
        let increaseCustomButton = UIButton(type: .system)
        increaseCustomButton.setTitle("A", for: .normal)
        // Fuente Bold y tamaño más grande para indicar "aumentar"
        increaseCustomButton.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        increaseCustomButton.setTitleColor(.white, for: .normal)
        increaseCustomButton.addTarget(self, action: #selector(increaseFontSize), for: .touchUpInside)
        // Ajuste de insets para que visualmente se pegue al botón anterior
        increaseCustomButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 10)
        increaseCustomButton.sizeToFit()


        // 4. Agrupar los dos botones en un UIStackView con espaciado cero (para pegarlos)
        let fontStackView = UIStackView(arrangedSubviews: [decreaseCustomButton, increaseCustomButton])
        fontStackView.axis = .horizontal
        fontStackView.spacing = 0 // ¡Esto elimina el espacio entre ellos!
        
        // 5. Crear un solo UIBarButtonItem con el StackView como customView
        let fontAdjustmentItem = UIBarButtonItem(customView: fontStackView)

        // --- FIN DE LA SOLUCIÓN ---
        
        // Asignar los botones a la barra de navegación:
        // fontAdjustmentItem (A's pegadas) y favoriteButton (Estrella) van ambos a la derecha.
        // El orden es: [fontAdjustmentItem, favoriteButton]. Los elementos se muestran de derecha a izquierda.
        navigationItem.leftBarButtonItems = [] // Quitamos los elementos de la izquierda
        navigationItem.rightBarButtonItems = [fontAdjustmentItem, favoriteButton]
    }

    // MARK: - Lógica de favoritos y fuente
    @objc private func favoriteButtonTapped() {
        guard let song = song else { return }
        
        isFavorite.toggle()
        updateFavoriteStatus(songIndex: song.index, isFavorite: isFavorite)
        setupNavigationButtons() // Actualiza la apariencia del botón de estrella
    }
    
    private func isSongFavorite(songIndex: Int) -> Bool {
        let favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
        return favorites.contains(songIndex)
    }
    
    private func updateFavoriteStatus(songIndex: Int, isFavorite: Bool) {
        var favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
        
        if isFavorite {
            if !favorites.contains(songIndex) {
                favorites.append(songIndex)
            }
        } else {
            if let indexToRemove = favorites.firstIndex(of: songIndex) {
                favorites.remove(at: indexToRemove)
            }
        }
        
        UserDefaults.standard.set(favorites, forKey: "favoriteSongs")
        
        // *** ARREGLO CLAVE: ENVIAR NOTIFICACIÓN ***
        // Esto le dice a FavoritesViewController y HinarioViewController que deben recargar sus datos.
        NotificationCenter.default.post(name: Notification.Name("FavoriteStatusChanged"), object: nil)
    }

    @objc private func increaseFontSize() {
        if currentFontSize < maxFontSize {
            currentFontSize += 1
            // Mantener el mismo tipo de fuente, solo cambiar el tamaño
            lyricsTextView.font = UIFont(descriptor: lyricsTextView.font!.fontDescriptor, size: currentFontSize)
        }
    }

    @objc private func decreaseFontSize() {
        if currentFontSize > minFontSize {
            currentFontSize -= 1
            // Mantener el mismo tipo de fuente, solo cambiar el tamaño
            lyricsTextView.font = UIFont(descriptor: lyricsTextView.font!.fontDescriptor, size: currentFontSize)
        }
    }
}
