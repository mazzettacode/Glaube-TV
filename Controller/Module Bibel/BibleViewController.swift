import UIKit

class BibleViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UISearchBarDelegate, UIScrollViewDelegate {
 
    private var bible: Bible?
    private var filteredBooks: [BibleBook] = []
    private var currentLanguage: BibleLanguage = .german
    
    // ✅ Propiedad para rastrear el scroll
    private var lastContentOffset: CGFloat = 0
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.searchBarStyle = .minimal
        sb.placeholder = "Suchen..."
        sb.translatesAutoresizingMaskIntoConstraints = false
        if let textfield = sb.value(forKey: "searchField") as? UITextField {
            textfield.textColor = .white
            textfield.backgroundColor = UIColor.white.withAlphaComponent(0.05)
            textfield.layer.cornerRadius = 15
            textfield.clipsToBounds = true
        }
        return sb
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 10, left: 20, bottom: 20, right: 20)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.register(BibleBookCell.self, forCellWithReuseIdentifier: "BibleBookCell")
        cv.translatesAutoresizingMaskIntoConstraints = false
        
        // ✅ SOLUCIÓN 1: Ocultar teclado al arrastrar hacia abajo
        cv.keyboardDismissMode = .onDrag
        
        return cv
    }()

    // --- NUEVO: ESTO ASEGURA QUE EL TABBAR VUELVA A APARECER ---
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // 1. Forzamos que la barra no esté escondida
        self.tabBarController?.tabBar.isHidden = false
        
        // 2. Si se quedó "enterrada" por algún scroll, la devolvemos a su sitio
        if let tabBar = self.tabBarController?.tabBar {
            let height = tabBar.frame.height
            let visibleY = self.view.frame.height - height
            UIView.animate(withDuration: 0.3) {
                tabBar.frame.origin.y = visibleY
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // --- NUEVO: ESTO CORRIGE EL BOTÓN DE VOLVER ATRÁS ---
        self.navigationController?.navigationBar.tintColor = .white
        
        setupGradientBackground()
        view.addSubview(searchBar)
        view.addSubview(collectionView)
        
        collectionView.dataSource = self
        collectionView.delegate = self
        searchBar.delegate = self
        
        setupConstraints()
        loadBibleData(language: .german)
        
        // ✅ SOLUCIÓN 2: Ocultar teclado al tocar fuera (en cualquier parte de la vista)
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false // Esto permite que las celdas sigan siendo clickeables
        view.addGestureRecognizer(tap)
        
        let langBtn = UIBarButtonItem(image: UIImage(systemName: "globe"), style: .plain, target: self, action: #selector(showLanguageMenu))
        langBtn.tintColor = .white
        navigationItem.rightBarButtonItem = langBtn
    }
    
    // Función auxiliar para bajar el teclado
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            searchBar.heightAnchor.constraint(equalToConstant: 50),
            
            collectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - TabBar Scroll Effect ✅
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let scrollDifference = scrollView.contentOffset.y - lastContentOffset
        guard let tabBar = self.tabBarController?.tabBar else { return }
        
        if scrollView.contentOffset.y <= 0 {
            if tabBar.isHidden { animateTabBar(isHidden: false) }
        } else if scrollDifference > 30 {
            animateTabBar(isHidden: true)
        } else if scrollDifference < -30 {
            animateTabBar(isHidden: false)
        }
        
        lastContentOffset = scrollView.contentOffset.y
    }

    private func animateTabBar(isHidden: Bool) {
        guard let tabBar = self.tabBarController?.tabBar, tabBar.isHidden != isHidden else { return }
        
        UIView.transition(with: tabBar, duration: 0.2, options: .transitionCrossDissolve) {
            tabBar.isHidden = isHidden
        }
    }

    // MARK: - CollectionView Methods
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredBooks.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BibleBookCell", for: indexPath) as! BibleBookCell
        cell.nameLabel.text = filteredBooks[indexPath.row].name
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (view.frame.width - 50) / 2
        return CGSize(width: width, height: 75)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        dismissKeyboard() // ✅ Bajar teclado al seleccionar un libro
        let chapterVC = BibleChapterViewController()
        chapterVC.book = filteredBooks[indexPath.row]
        chapterVC.hidesBottomBarWhenPushed = false
        chapterVC.currentLanguage = self.currentLanguage
        navigationController?.pushViewController(chapterVC, animated: true)
    }

    // MARK: - Data & Logic
    private func loadBibleData(language: BibleLanguage) {
        self.currentLanguage = language
        guard let url = Bundle.main.url(forResource: language.rawValue, withExtension: "json") else { return }
        do {
            let data = try Data(contentsOf: url)
            self.bible = try JSONDecoder().decode(Bible.self, from: data)
            self.filteredBooks = self.bible ?? []
            collectionView.reloadData()
            title = language.displayName
        } catch { print(error) }
    }

    @objc private func showLanguageMenu() {
        dismissKeyboard() // ✅ Bajar teclado al abrir el menú de idiomas
        let alert = UIAlertController(title: "Sprache", message: nil, preferredStyle: .actionSheet)
        for lang in BibleLanguage.allCases {
            alert.addAction(UIAlertAction(title: lang.displayName, style: .default) { _ in self.loadBibleData(language: lang) })
        }
        alert.addAction(UIAlertAction(title: "Abbrechen", style: .cancel))
        present(alert, animated: true)
    }
    
    // MARK: - SearchBar Delegate
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filteredBooks = searchText.isEmpty ? (bible ?? []) : (bible?.filter { $0.name.lowercased().contains(searchText.lowercased()) } ?? [])
        collectionView.reloadData()
    }

    // ✅ SOLUCIÓN 3: Ocultar teclado cuando el usuario pulsa el botón "Buscar" (Enter)
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
