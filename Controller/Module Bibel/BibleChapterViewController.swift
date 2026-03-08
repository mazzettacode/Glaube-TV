import UIKit

class BibleChapterViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    
    var book: BibleBook?
    var currentLanguage: BibleLanguage = .german
    private var filteredChapterIndices: [Int] = []
    
    // ✅ Propiedad para rastrear el scroll
    private var lastContentOffset: CGFloat = 0
    
    // CAMBIO: De UITableView a UICollectionView para que sea igual a BibleViewController
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 10, left: 20, bottom: 20, right: 20)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        // Usamos BibleBookCell para que el diseño sea idéntico
        cv.register(BibleBookCell.self, forCellWithReuseIdentifier: "BibleBookCell")
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Aseguramos que el TabBar esté visible al entrar o volver
        self.tabBarController?.tabBar.isHidden = false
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
        
        // Configuración de navegación
        self.navigationController?.navigationBar.tintColor = .white
        self.navigationItem.title = book?.name ?? "Kapitel"
        
        setupGradientBackground()
        
        // Configurar Colección
        view.addSubview(collectionView)
        collectionView.dataSource = self
        collectionView.delegate = self // ✅ Delegado asignado
        
        setupConstraints()
        
        if let count = book?.chapters.count {
            filteredChapterIndices = Array(0..<count)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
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

    // MARK: - CollectionView DataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredChapterIndices.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BibleBookCell", for: indexPath) as! BibleBookCell
        
        let num = filteredChapterIndices[indexPath.row] + 1
        let prefix: String
        switch currentLanguage {
            case .german: prefix = "Kapitel"
            case .english: prefix = "Chapter"
            case .spanish, .portuguese: prefix = "Capítulo"
            case .russian: prefix = "Глава"
        }
        
        cell.nameLabel.text = "\(prefix) \(num)"
        return cell
    }

    // MARK: - Layout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (view.frame.width - 50) / 2
        return CGSize(width: width, height: 75)
    }

    // MARK: - Navigation
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let verseVC = BibleVerseViewController()
        verseVC.book = book
        verseVC.chapterIndex = filteredChapterIndices[indexPath.row]
        // Mantenemos el TabBar visible al navegar
        verseVC.hidesBottomBarWhenPushed = false
        navigationController?.pushViewController(verseVC, animated: true)
    }
}
