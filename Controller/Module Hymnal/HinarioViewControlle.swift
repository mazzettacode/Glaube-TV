import UIKit

class HinarioViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, UIScrollViewDelegate {

    // MARK: - Propiedades
    private var songs: [Song] = []
    private var filteredSongs: [Song] = []
    private var lastContentOffset: CGFloat = 0

    // MARK: - UI Elements
    private lazy var favoritesButton: UIButton = {
        let button = UIButton(type: .system)
        var config = UIButton.Configuration.filled()
        config.title = "Alle Favoriten anzeigen"
        let icon = UIImage(systemName: "music.note.list")
        config.image = icon
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        config.imagePadding = 8
        config.imagePlacement = .leading
        config.baseForegroundColor = .white
        config.baseBackgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0)
        config.background.cornerRadius = 12
        config.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
        button.configuration = config
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.3
        button.addTarget(self, action: #selector(favoritesButtonTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        button.alpha = 0
        button.isHidden = true
        return button
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Gesangbuch"
        label.font = UIFont.systemFont(ofSize: 28, weight: .heavy)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 4)
        label.layer.shadowOpacity = 0.7
        label.layer.shadowRadius = 6
        label.alpha = 0
        return label
    }()
    
    private let searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "Suchen"
        searchBar.barStyle = .black
        searchBar.searchTextField.textColor = .white
        searchBar.searchBarStyle = .minimal
        searchBar.setImage(UIImage(systemName: "magnifyingglass"), for: .search, state: .normal)
        if let searchTextField = searchBar.value(forKey: "searchField") as? UITextField {
            searchTextField.textAlignment = .left
            searchTextField.backgroundColor = UIColor(white: 1.0, alpha: 0.05)
            searchTextField.layer.cornerRadius = 15
        }
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.alpha = 0
        return searchBar
    }()
    
    let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.keyboardDismissMode = .onDrag
        tableView.alpha = 0
        return tableView
    }()
    
    private let WrapperViewTag = 100
    private let textLabelTag = 101
    private let starImageViewTag = 102

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupGradientBackground()
        setupLayout()
        loadSongs()
        searchBar.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.refreshFavoritesStatus()
        self.tabBarController?.tabBar.isHidden = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        performEntranceAnimations()
    }

    private func performEntranceAnimations() {
        let duration: TimeInterval = 0.5
        UIView.animate(withDuration: duration) {
            self.titleLabel.alpha = 1
            self.searchBar.alpha = 1
            self.tableView.alpha = 1
            if !self.favoritesButton.isHidden {
                self.favoritesButton.alpha = 1
            }
        }
    }

    private func setupLayout() {
        view.addSubview(titleLabel)
        view.addSubview(searchBar)
        view.addSubview(favoritesButton)
        view.addSubview(tableView)

        let safeArea = view.safeAreaLayoutGuide
        tableView.rowHeight = 65.0

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 5),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            searchBar.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            searchBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            searchBar.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.90),
            
            favoritesButton.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 10),
            favoritesButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            favoritesButton.heightAnchor.constraint(equalToConstant: 40),
            
            tableView.topAnchor.constraint(equalTo: favoritesButton.bottomAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    func refreshFavoritesStatus() {
        let favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
        let hasFavorites = !favorites.isEmpty
        favoritesButton.isHidden = !hasFavorites
        if hasFavorites { favoritesButton.alpha = 1 }
        tableView.reloadData()
    }

    @objc private func favoritesButtonTapped() {
        let favoritesVC = FavoritesViewController()
        self.navigationController?.pushViewController(favoritesVC, animated: true)
    }

    // MARK: - TableView Effects ✅ (EL EFECTO QUE BUSCABAS)
    
    func tableView(_ tableView: UITableView, didHighlightRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath),
           let wrapper = cell.contentView.viewWithTag(WrapperViewTag) {
            UIView.animate(withDuration: 0.1) {
                wrapper.transform = CGAffineTransform(scaleX: 0.94, y: 0.94)
                wrapper.backgroundColor = UIColor.white.withAlphaComponent(0.15)
            }
        }
    }

    func tableView(_ tableView: UITableView, didUnhighlightRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath),
           let wrapper = cell.contentView.viewWithTag(WrapperViewTag) {
            UIView.animate(withDuration: 0.1) {
                wrapper.transform = .identity
                wrapper.backgroundColor = .clear // O el color original que definas
            }
        }
    }

    // MARK: - TableView DataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredSongs.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let song = filteredSongs[indexPath.row]
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        
        cell.contentView.subviews.filter({ $0.tag == WrapperViewTag || $0.tag == textLabelTag || $0.tag == starImageViewTag }).forEach { $0.removeFromSuperview() }
        
        let wrapperView = UIView()
        wrapperView.tag = WrapperViewTag
        wrapperView.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        wrapperView.layer.borderWidth = 1.0
        wrapperView.layer.cornerRadius = 15
        wrapperView.backgroundColor = .clear // Aseguramos estado inicial
        wrapperView.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(wrapperView)
        
        let songTitleLabel = UILabel()
        songTitleLabel.tag = textLabelTag
        songTitleLabel.textColor = .white
        songTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        songTitleLabel.text = "\(song.index)    \(song.name)"
        songTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperView.addSubview(songTitleLabel)
        
        let starImageView = UIImageView()
        starImageView.tag = starImageViewTag
        starImageView.tintColor = .systemYellow
        starImageView.image = UIImage(systemName: "star.fill")
        starImageView.translatesAutoresizingMaskIntoConstraints = false
        wrapperView.addSubview(starImageView)
        
        NSLayoutConstraint.activate([
            wrapperView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 5),
            wrapperView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -5),
            wrapperView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 20),
            wrapperView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -20),
            
            songTitleLabel.leadingAnchor.constraint(equalTo: wrapperView.leadingAnchor, constant: 15),
            songTitleLabel.centerYAnchor.constraint(equalTo: wrapperView.centerYAnchor),
            
            starImageView.trailingAnchor.constraint(equalTo: wrapperView.trailingAnchor, constant: -15),
            starImageView.centerYAnchor.constraint(equalTo: wrapperView.centerYAnchor),
            starImageView.widthAnchor.constraint(equalToConstant: 18),
            starImageView.heightAnchor.constraint(equalToConstant: 18)
        ])

        let favorites = UserDefaults.standard.array(forKey: "favoriteSongs") as? [Int] ?? []
        starImageView.isHidden = !favorites.contains(song.index)
        
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let detailVC = SongDetailViewController()
        detailVC.song = filteredSongs[indexPath.row]
        navigationController?.pushViewController(detailVC, animated: true)
    }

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

    // MARK: - Search & Data
    private func loadSongs() {
        guard let url = Bundle.main.url(forResource: "songs", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return }
        songs = (try? JSONDecoder().decode([Song].self, from: data)) ?? []
        filteredSongs = songs
        tableView.reloadData()
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filteredSongs = searchText.isEmpty ? songs : songs.filter {
            $0.name.lowercased().contains(searchText.lowercased()) || "\($0.index)".contains(searchText)
        }
        tableView.reloadData()
    }
}
