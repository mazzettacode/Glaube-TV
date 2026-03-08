import UIKit

// MARK: - MusicListCell (Celda Profesional con Sombra)
class MusicListCell: UICollectionViewCell {
    
    private let shadowContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = .clear
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.6
        v.layer.shadowOffset = CGSize(width: 0, height: 4)
        v.layer.shadowRadius = 5
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let coverImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 8
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = .systemFont(ofSize: 16, weight: .bold)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let artistLabel: UILabel = {
        let l = UILabel()
        l.textColor = .lightGray
        l.font = .systemFont(ofSize: 14, weight: .regular)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(shadowContainerView)
        shadowContainerView.addSubview(coverImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(artistLabel)
        
        NSLayoutConstraint.activate([
            shadowContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 5),
            shadowContainerView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            shadowContainerView.widthAnchor.constraint(equalToConstant: 52),
            shadowContainerView.heightAnchor.constraint(equalToConstant: 52),
            
            coverImageView.topAnchor.constraint(equalTo: shadowContainerView.topAnchor),
            coverImageView.leadingAnchor.constraint(equalTo: shadowContainerView.leadingAnchor),
            coverImageView.trailingAnchor.constraint(equalTo: shadowContainerView.trailingAnchor),
            coverImageView.bottomAnchor.constraint(equalTo: shadowContainerView.bottomAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: shadowContainerView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.centerYAnchor, constant: 2),
            
            artistLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            artistLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            artistLabel.topAnchor.constraint(equalTo: contentView.centerYAnchor, constant: 2)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError("init") }
    
    func configure(with music: Music) {
        titleLabel.text = music.title
        artistLabel.text = music.artist
        coverImageView.image = UIImage(named: music.coverImage)
        // Optimización de sombra para scroll fluido
        shadowContainerView.layer.shadowPath = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 52, height: 52), cornerRadius: 8).cgPath
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.2) {
                self.alpha = self.isHighlighted ? 0.7 : 1.0
            }
        }
    }
}

// MARK: - MusicViewController
class MusicViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UISearchBarDelegate, UIScrollViewDelegate {
    
    private var allSongs: [Music] = []
    private var filteredSongs: [Music] = []
    
    // --- MINI PLAYER UI ---
    private let miniPlayerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 0.05, green: 0.10, blue: 0.25, alpha: 0.98)
        v.layer.cornerRadius = 15
        v.isHidden = true
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.5
        v.layer.shadowOffset = CGSize(width: 0, height: 5)
        v.layer.shadowRadius = 12
        return v
    }()
    
    private let titleContainerView: UIView = {
        let v = UIView()
        v.clipsToBounds = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
    
    private let miniTitleLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()
    
    private let miniPlayButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "play.fill"), for: .normal)
        b.tintColor = .white
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let miniNextButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "forward.fill"), for: .normal)
        b.tintColor = .white
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.searchBarStyle = .minimal
        sb.placeholder = "Suchen..."
        sb.translatesAutoresizingMaskIntoConstraints = false
        if let textfield = sb.value(forKey: "searchField") as? UITextField {
            textfield.textColor = .white
            textfield.backgroundColor = UIColor.white.withAlphaComponent(0.05)
            textfield.layer.cornerRadius = 15
        }
        return sb
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 15
        layout.sectionInset = UIEdgeInsets(top: 10, left: 15, bottom: 100, right: 15)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.register(MusicListCell.self, forCellWithReuseIdentifier: "MusicCell")
        cv.translatesAutoresizingMaskIntoConstraints = false
        // Solución Teclado 1: Al arrastrar
        cv.keyboardDismissMode = .onDrag
        return cv
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Mediatehk"
        self.setupGradientBackground()
        
        view.addSubview(searchBar)
        view.addSubview(collectionView)
        setupMiniPlayerUI()
        
        collectionView.dataSource = self
        collectionView.delegate = self
        searchBar.delegate = self
        
        setupConstraints()
        loadSongsManually()
        setupAudioManagerCallbacks()
        
        // Solución Teclado 2: Al tocar fuera
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = false // TabBar fijo
    }

    private func setupMiniPlayerUI() {
        view.addSubview(miniPlayerView)
        miniPlayerView.addSubview(titleContainerView)
        titleContainerView.addSubview(miniTitleLabel)
        miniPlayerView.addSubview(miniPlayButton)
        miniPlayerView.addSubview(miniNextButton)
        
        miniPlayButton.addTarget(self, action: #selector(handleMiniPlay), for: .touchUpInside)
        miniNextButton.addTarget(self, action: #selector(handleMiniNext), for: .touchUpInside)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(presentDetail))
        miniPlayerView.addGestureRecognizer(tap)
        
        NSLayoutConstraint.activate([
            miniPlayerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            miniPlayerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 15),
            miniPlayerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -15),
            miniPlayerView.heightAnchor.constraint(equalToConstant: 64),
            
            titleContainerView.leadingAnchor.constraint(equalTo: miniPlayerView.leadingAnchor, constant: 15),
            titleContainerView.centerYAnchor.constraint(equalTo: miniPlayerView.centerYAnchor),
            titleContainerView.trailingAnchor.constraint(equalTo: miniPlayButton.leadingAnchor, constant: -15),
            titleContainerView.heightAnchor.constraint(equalToConstant: 30),
            
            miniTitleLabel.leadingAnchor.constraint(equalTo: titleContainerView.leadingAnchor),
            miniTitleLabel.centerYAnchor.constraint(equalTo: titleContainerView.centerYAnchor),
            
            miniNextButton.trailingAnchor.constraint(equalTo: miniPlayerView.trailingAnchor, constant: -15),
            miniNextButton.centerYAnchor.constraint(equalTo: miniPlayerView.centerYAnchor),
            miniNextButton.widthAnchor.constraint(equalToConstant: 40),
            
            miniPlayButton.trailingAnchor.constraint(equalTo: miniNextButton.leadingAnchor, constant: -5),
            miniPlayButton.centerYAnchor.constraint(equalTo: miniPlayerView.centerYAnchor),
            miniPlayButton.widthAnchor.constraint(equalToConstant: 40)
        ])
    }

    // MARK: - Audio Logic
    private func setupAudioManagerCallbacks() {
        AudioManager.shared.onSongChange = { [weak self] in self?.updateMiniPlayerUI() }
        AudioManager.shared.onPlaybackStatusChange = { [weak self] isPlaying in
            let icon = isPlaying ? "pause.fill" : "play.fill"
            self?.miniPlayButton.setImage(UIImage(systemName: icon), for: .normal)
        }
    }

    private func updateMiniPlayerUI() {
        guard !AudioManager.shared.songs.isEmpty else { return }
        let song = AudioManager.shared.songs[AudioManager.shared.currentIndex]
        miniTitleLabel.text = song.title
        miniPlayerView.isHidden = false
    }

    @objc func handleMiniPlay() { AudioManager.shared.togglePlay() }
    @objc func handleMiniNext() {
        let nextIndex = (AudioManager.shared.currentIndex + 1) % allSongs.count
        AudioManager.shared.loadSong(at: nextIndex, songs: allSongs)
    }
    @objc func presentDetail() {
        let detailVC = MusicDetailViewController()
        detailVC.songs = AudioManager.shared.songs
        detailVC.currentIndex = AudioManager.shared.currentIndex
        detailVC.modalPresentationStyle = .pageSheet
        present(detailVC, animated: true)
    }

    // MARK: - Data Source
    private func loadSongsManually() {
        allSongs = [
            Music(title: "Zwischen Olivenbäume und Stille", fileName: "1_Zwischen Olivenbäume und Stille.mp3", coverImage: "foto 1", artist: "GlaubeTV"),
            Music(title: "Höre mein Gebet", fileName: "2_Höre mein Gebet.mp3", coverImage: "foto 2", artist: "GlaubeTV"),
            Music(title: "Kristallene Wasser", fileName: "3_Kristallene Wasser.mp3", coverImage: "foto 3", artist: "GlaubeTV"),
            Music(title: "Erneuere mich", fileName: "4_Erneuere mich.mp3", coverImage: "foto 4", artist: "GlaubeTV"),
            Music(title: "Christus lebt in mir", fileName: "5_Christus lebt in mir.mp3", coverImage: "foto 5", artist: "GlaubeTV"),
            Music(title: "Im Geist, in der Wahrheit", fileName: "6_Im Geist, in der Wahrheit.mp3", coverImage: "foto 6", artist: "GlaubeTV"),
            Music(title: "Nah bei Dir", fileName: "7_Nah bei Dir.mp3", coverImage: "foto 7", artist: "GlaubeTV"),
            Music(title: "Der Name", fileName: "8_Der Name.mp3", coverImage: "foto 8", artist: "GlaubeTV"),
            Music(title: "Haus des Töpfers", fileName: "9_Haus des Töpfers.mp3", coverImage: "foto 9", artist: "GlaubeTV"),
            Music(title: "Heiligster", fileName: "10_Heiligster.mp3", coverImage: "foto 10", artist: "GlaubeTV"),
            Music(title: "Nichts mehr", fileName: "11_Nichts mehr.mp3", coverImage: "foto 11", artist: "GlaubeTV"),
            Music(title: "Psalm 23", fileName: "12_Psalm 23.mp3", coverImage: "foto 12", artist: "GlaubeTV"),
            Music(title: "Nimm das Mahl", fileName: "13_Nimm das Mahl .mp3", coverImage: "foto 13", artist: "GlaubeTV"),
            Music(title: "Psalm 121 - Hüter Israels", fileName: "14_Psalm 121 - Hüter Israels.mp3", coverImage: "foto 14", artist: "GlaubeTV"),
            Music(title: "Suche zuerst das Reich Gottes", fileName: "15_Suche zuerst das Reich Gottes.mp3", coverImage: "foto 15", artist: "GlaubeTV"),
            Music(title: "War mein Herr schon da", fileName: "16_War mein Herr schon da .mp3", coverImage: "foto 16", artist: "GlaubeTV"),
            Music(title: "Weil Jesus lebt", fileName: "17_Weil Jesus lebt.mp3", coverImage: "foto 17", artist: "GlaubeTV"),
            Music(title: "Wertvoller Name", fileName: "18_Wertvoller Name.mp3", coverImage: "foto 18", artist: "GlaubeTV"),
            Music(title: "Wie Große bist Du", fileName: "19_Wie Große bist Du.mp3", coverImage: "foto 19", artist: "GlaubeTV"),
            Music(title: "Wie soll ich dem Herr vergelten", fileName: "20_Wie soll ich dem Herr vergelten.mp3", coverImage: "foto 20", artist: "GlaubeTV"),
            Music(title: "Wird alles gut werden", fileName: "21_Wird alles gut werden.mp3", coverImage: "foto 21", artist: "GlaubeTV")
        ]
        filteredSongs = allSongs
        collectionView.reloadData()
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

    // MARK: - CollectionView Methods
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredSongs.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MusicCell", for: indexPath) as! MusicListCell
        cell.configure(with: filteredSongs[indexPath.row])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: view.frame.width - 30, height: 65)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        dismissKeyboard() // Solución Teclado 4: Al seleccionar
        AudioManager.shared.loadSong(at: indexPath.row, songs: self.filteredSongs)
        presentDetail()
    }
    
    // MARK: - SearchBar Methods
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filteredSongs = searchText.isEmpty ? allSongs : allSongs.filter {
            $0.title.lowercased().contains(searchText.lowercased()) ||
            $0.artist.lowercased().contains(searchText.lowercased())
        }
        collectionView.reloadData()
    }

    // Solución Teclado 3: Botón Buscar
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
