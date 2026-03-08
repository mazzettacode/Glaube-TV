import UIKit

class BibleVerseViewController: UIViewController, UITextViewDelegate {
    
    // MARK: - Propiedades de Persistencia de Fuente
    private let FONT_KEY = "BibleVerseFontSize"
    private let DEFAULT_FONT_SIZE: CGFloat = 17.0
    private let MIN_FONT_SIZE: CGFloat = 14.0
    private let MAX_FONT_SIZE: CGFloat = 28.0
    
    // Propiedad para el tamaño actual, inicializada desde UserDefaults o el valor por defecto.
    private var currentFontSize: CGFloat = UserDefaults.standard.object(forKey: "BibleVerseFontSize") as? CGFloat ?? 17.0
    
    // Propiedad para rastrear el último offset del scroll (Para animación TabBar)
    private var lastContentOffset: CGFloat = 0
    
    // Propiedad para recibir el libro completo
    var book: BibleBook?
    // Propiedad para recibir el índice del capítulo seleccionado (0-based)
    var chapterIndex: Int?
    
    // Asumiendo que 'Chapter' es el tipo de array de versos, como [[String]]
    typealias Chapter = [String]
    
    private lazy var textView: UITextView = {
        let tv = UITextView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.backgroundColor = .clear
        tv.isEditable = false
        tv.textColor = .white
        
        // El tamaño de la fuente se establecerá en viewDidLoad
        tv.font = UIFont.systemFont(ofSize: currentFontSize)
        
        tv.textContainerInset = UIEdgeInsets(top: 20, left: 15, bottom: 20, right: 15) // Padding
        
        // Sombra de texto
        tv.layer.shadowColor = UIColor.black.cgColor
        tv.layer.shadowRadius = 2.0
        tv.layer.shadowOpacity = 0.5
        tv.layer.shadowOffset = CGSize(width: 1, height: 1)
        
        return tv
    }()
    
    // MARK: - Ciclo de Vida
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // AGREGA ESTA LÍNEA AQUÍ:
            self.navigationController?.navigationBar.tintColor = .white
            
            if let bookName = book?.name, let chapter = chapterIndex {
                self.navigationItem.title = "\(bookName) \(chapter + 1)"
            }
        
        // Usaremos el comportamiento de insets por defecto de la Safe Area,
        // ya que el texto ya no pasará por detrás de las barras.
        
        setupGradientBackground() // Función existente (sin tocar)
        setupFontSizeButtons() // Configurar botones de fuente
        
        setupLayout()
        displayChapterText()
        
        // Asegurar que el font se cargue con el valor persistente
        textView.font = UIFont.systemFont(ofSize: currentFontSize)
        
        // Asignar el delegado del scroll al textView
        textView.delegate = self
        // Inicializar el offset
        lastContentOffset = textView.contentOffset.y
    }
    
    // ✅ (BIBLE VERSE VC) Configuración de la Barra de Navegación Transparente y Desenfocada
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        guard let navigationBar = self.navigationController?.navigationBar else { return }
        
        // ✅ APLICAR EFECTO DE DESENFOQUE (BLUR) para esta vista específica
        if #available(iOS 13.0, *) {
            let appearance = UINavigationBarAppearance()
            
            // 1. Configurar un fondo transparente para empezar
            appearance.configureWithTransparentBackground()
            
            // 2. Añadir el efecto de desenfoque (Blur).
            let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
            appearance.backgroundEffect = blurEffect
            
            // 3. Quitar la línea de separación
            appearance.shadowColor = .clear
            
            // 4. Configurar el color del título (blanco)
            appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            
            // Aplicar la apariencia para el estado normal y el borde de scroll
            navigationBar.standardAppearance = appearance
            navigationBar.scrollEdgeAppearance = appearance
            
            // 5. Configurar los colores de los botones
            navigationBar.tintColor = .white
            
        } else {
            // Fallback para iOS < 13: hacerlo semitransparente
            navigationBar.setBackgroundImage(UIImage(), for: .default)
            navigationBar.shadowImage = UIImage()
            navigationBar.isTranslucent = true
            navigationBar.tintColor = .white
            navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        }
    }
    
    // Restaurar la barra de navegación a un estado **COMPLETAMENTE TRANSPARENTE**
    // para que las vistas con degradado (InicioVC, GesangbuchVC) no muestren gris.
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        guard let navigationBar = self.navigationController?.navigationBar else { return }

        // Restaurar a transparencia pura para no afectar a los otros VC con fondo degradado.
        if #available(iOS 13.0, *) {
            let clearAppearance = UINavigationBarAppearance()
            
            // Usamos fondo completamente transparente y sin efecto
            clearAppearance.configureWithTransparentBackground()
            clearAppearance.backgroundEffect = nil
            clearAppearance.shadowColor = .clear
            
            // Aplicar la apariencia transparente
            navigationBar.standardAppearance = clearAppearance
            navigationBar.scrollEdgeAppearance = clearAppearance
            
            // Restablecer el color de los botones
            navigationBar.tintColor = .white // O el color que usen tus otras vistas
            navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white] // Si aplica
            
        } else {
            // Fallback para versiones antiguas
            self.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
            self.navigationController?.navigationBar.shadowImage = UIImage()
            navigationBar.isTranslucent = true
            navigationBar.tintColor = .white
            navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        }
        
        // Asegurar la translucidez (que el color de la vista se extienda)
        navigationBar.isTranslucent = true
    }
    
    // MARK: - Configuración de Botones de Fuente (PRESERVADO)
    private func setupFontSizeButtons() {
        // ... (Tu código de botones de fuente original)
        // 1. Botón para Reducir Fuente (A más pequeña)
        let decreaseCustomButton = UIButton(type: .system)
        decreaseCustomButton.setTitle("A", for: .normal)
        decreaseCustomButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        decreaseCustomButton.setTitleColor(.white, for: .normal)
        decreaseCustomButton.addTarget(self, action: #selector(decreaseFontSize), for: .touchUpInside)
        decreaseCustomButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
        
        // 2. Botón para Aumentar Fuente (A más grande)
        let increaseCustomButton = UIButton(type: .system)
        increaseCustomButton.setTitle("A", for: .normal)
        increaseCustomButton.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        increaseCustomButton.setTitleColor(.white, for: .normal)
        increaseCustomButton.addTarget(self, action: #selector(increaseFontSize), for: .touchUpInside)
        increaseCustomButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 10)
        
        // 3. StackView para agrupar los botones
        let stackView = UIStackView(arrangedSubviews: [decreaseCustomButton, increaseCustomButton])
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 0 // Los insets se encargan de la separación
        
        // 4. Contenedor para el UIBarButtonItem
        let customView = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 44))
        customView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: customView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: customView.bottomAnchor),
            stackView.trailingAnchor.constraint(equalTo: customView.trailingAnchor),
            stackView.leadingAnchor.constraint(equalTo: customView.leadingAnchor)
        ])
        
        // 5. Asignar al rightBarButtonItem
        let barButton = UIBarButtonItem(customView: customView)
        self.navigationItem.rightBarButtonItem = barButton
    }
    
    // MARK: - Lógica de Fuente (PRESERVADO)
    
    @objc private func decreaseFontSize() {
        let newSize = max(currentFontSize - 2, MIN_FONT_SIZE)
        if newSize != currentFontSize {
            currentFontSize = newSize
            textView.font = UIFont.systemFont(ofSize: currentFontSize)
            UserDefaults.standard.set(currentFontSize, forKey: FONT_KEY)
        }
    }
    
    @objc private func increaseFontSize() {
        let newSize = min(currentFontSize + 2, MAX_FONT_SIZE)
        if newSize != currentFontSize {
            currentFontSize = newSize
            textView.font = UIFont.systemFont(ofSize: currentFontSize)
            UserDefaults.standard.set(currentFontSize, forKey: FONT_KEY)
        }
    }
    
    // MARK: - Configuración de Layout (SIN CAMBIOS)
    private func setupLayout() {
        view.addSubview(textView)
        // Anclamos a la Safe Area para evitar que el texto pase por detrás de las barras.
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            textView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    // MARK: - Lógica para Mostrar el Texto (PRESERVADO)
    private func displayChapterText() {
        guard let book = book,
              let chapterIndex = chapterIndex,
              chapterIndex < book.chapters.count else {
            textView.text = "Error al cargar el capítulo."
            return
        }
        
        let chapterNumber = chapterIndex + 1
        
        // Configurar el título de la barra de navegación
        self.navigationItem.title = "\(book.abbrev.uppercased()) \(chapterNumber)"
        
        let verses: Chapter = book.chapters[chapterIndex]
        
        // Formatear el texto
        var fullText = ""
        for (verseIndex, verseText) in verses.enumerated() {
            let verseNumber = verseIndex + 1
            fullText += "[\(verseNumber)] \(verseText)\n\n"
        }
        
        textView.text = fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Forzar el desplazamiento al inicio (0, 0)
        DispatchQueue.main.async { [weak self] in
            self?.textView.setContentOffset(CGPoint.zero, animated: false)
        }
    }
    
    // ---
    // MARK: - UITextViewDelegate y Animación de TabBar (PRESERVADO)
    // ---
    
    // Función auxiliar para manejar la animación del TabBar
    private func animateTabBar(tabBar: UITabBar, shouldHide: Bool) {
        let height = tabBar.frame.height
        // Calcula la posición final: abajo de la pantalla si se oculta, o en su posición normal si se muestra
        let newY: CGFloat = shouldHide ? view.frame.height : view.frame.height - height
        
        // Solo animamos si la posición final es diferente a la actual
        guard tabBar.frame.origin.y != newY else { return }
        
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut], animations: {
            // Animamos la propiedad 'frame.origin.y' para deslizarla
            tabBar.frame.origin.y = newY
        }, completion: nil)
    }
    
    // Guardar el offset inicial
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        lastContentOffset = scrollView.contentOffset.y
    }
    
    // Lógica de ocultar/mostrar TabBar con animación
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let scrollDifference = scrollView.contentOffset.y - lastContentOffset
        
        guard let tabBar = self.tabBarController?.tabBar else { return }
        
        let tabBarVisibleY = view.frame.height - tabBar.frame.height
        
        // Evitar que reaccione si el TextView está en la parte superior y rebota
        if scrollView.contentOffset.y <= -scrollView.contentInset.top {
            // Mostrar si no está visible
            if tabBar.frame.origin.y != tabBarVisibleY {
                animateTabBar(tabBar: tabBar, shouldHide: false)
            }
            lastContentOffset = scrollView.contentOffset.y
            return
        }
        
        // Deslizando hacia arriba (Ocultar TabBar)
        if scrollDifference > 10 {
            // Ocultar (deslizar hacia abajo)
            animateTabBar(tabBar: tabBar, shouldHide: true)
        }
        // Deslizando hacia abajo (Mostrar TabBar)
        else if scrollDifference < -10 {
            // Mostrar (deslizar hacia arriba)
            animateTabBar(tabBar: tabBar, shouldHide: false)
        }
        
        lastContentOffset = scrollView.contentOffset.y
    }
}
