import UIKit
import AVFoundation
import MediaPlayer

class MusicDetailViewController: UIViewController {
    
    var songs: [Music] = []
    var currentIndex: Int = 0
    
    // --- LÓGICA DE AUDIO ---
    var player: AVPlayer? { return AudioManager.shared.player }
    var isPlaying: Bool { return AudioManager.shared.isPlaying }
    var isShuffle = false
    var timeObserver: Any?

    // --- UI ELEMENTS ---
    private let albumImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.layer.shadowColor = UIColor.black.cgColor
        iv.layer.shadowOpacity = 0.3
        iv.layer.shadowOffset = CGSize(width: 0, height: 6)
        iv.layer.shadowRadius = 10
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = .systemFont(ofSize: 18, weight: .semibold)
        l.textAlignment = .left
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let artistLabel: UILabel = {
        let l = UILabel()
        l.textColor = .systemPink
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textAlignment = .left
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let slider: UISlider = {
        let s = UISlider()
        s.minimumTrackTintColor = .white
        s.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.1)
        let config = UIImage.SymbolConfiguration(pointSize: 7)
        s.setThumbImage(UIImage(systemName: "circle.fill", withConfiguration: config), for: .normal)
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private let currentTimeLabel: UILabel = {
        let l = UILabel()
        l.textColor = .lightGray
        l.font = .systemFont(ofSize: 11)
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let durationLabel: UILabel = {
        let l = UILabel()
        l.textColor = .lightGray
        l.font = .systemFont(ofSize: 11)
        l.textAlignment = .right
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let playButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.tintColor = .white
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let nextButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .medium)
        btn.setImage(UIImage(systemName: "forward.fill", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let prevButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .medium)
        btn.setImage(UIImage(systemName: "backward.fill", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let volumeSlider: UISlider = {
        let s = UISlider()
        let config = UIImage.SymbolConfiguration(pointSize: 10)
        s.minimumValueImage = UIImage(systemName: "speaker.fill", withConfiguration: config)
        s.maximumValueImage = UIImage(systemName: "speaker.wave.3.fill", withConfiguration: config)
        s.tintColor = .systemGray
        s.value = 0.7
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private let shuffleButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        btn.setImage(UIImage(systemName: "shuffle", withConfiguration: config), for: .normal)
        btn.tintColor = .systemGray
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Llamamos al nuevo gradiente azul lipo
        setupDetailGradient()
        
        setupUI()
        updateUIState()
        setupTimeObserver()
        
        NotificationCenter.default.addObserver(self, selector: #selector(songDidEnd), name: .AVPlayerItemDidPlayToEndTime, object: nil)
    }
    
    // --- NUEVO GRADIENTE AZUL LIPO ---
    private func setupDetailGradient() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        
        // Colores Azul Lipo: un poco más claro arriba, profundo abajo
        let topColor = UIColor(red: 0.05, green: 0.12, blue: 0.30, alpha: 1.0).cgColor
        let bottomColor = UIColor(red: 0.02, green: 0.04, blue: 0.10, alpha: 1.0).cgColor
        
        gradientLayer.colors = [topColor, bottomColor]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupUI() {
        view.addSubview(albumImageView)
        view.addSubview(titleLabel)
        view.addSubview(artistLabel)
        view.addSubview(slider)
        view.addSubview(currentTimeLabel)
        view.addSubview(durationLabel)
        view.addSubview(volumeSlider)
        view.addSubview(shuffleButton)
        
        let controlsStack = UIStackView(arrangedSubviews: [prevButton, playButton, nextButton])
        controlsStack.axis = .horizontal
        controlsStack.distribution = .fillEqually
        controlsStack.alignment = .center
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controlsStack)

        let margin: CGFloat = 45

        NSLayoutConstraint.activate([
            albumImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 70),
            albumImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            albumImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.65),
            albumImageView.heightAnchor.constraint(equalTo: albumImageView.widthAnchor),

            titleLabel.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),

            artistLabel.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 70),
            artistLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            artistLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),

            slider.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 120),
            slider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            slider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),

            currentTimeLabel.topAnchor.constraint(equalTo: slider.bottomAnchor, constant: 8),
            currentTimeLabel.leadingAnchor.constraint(equalTo: slider.leadingAnchor),

            durationLabel.topAnchor.constraint(equalTo: slider.bottomAnchor, constant: 8),
            durationLabel.trailingAnchor.constraint(equalTo: slider.trailingAnchor),

            controlsStack.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 180),
            controlsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            controlsStack.widthAnchor.constraint(equalToConstant: 220),
            controlsStack.heightAnchor.constraint(equalToConstant: 50),
            
            playButton.widthAnchor.constraint(equalToConstant: 60),

            volumeSlider.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 260),
            volumeSlider.leadingAnchor.constraint(equalTo: slider.leadingAnchor, constant: 10),
            volumeSlider.trailingAnchor.constraint(equalTo: slider.trailingAnchor, constant: -10),

            shuffleButton.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 320),
            shuffleButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        playButton.addTarget(self, action: #selector(togglePlay), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextSong), for: .touchUpInside)
        prevButton.addTarget(self, action: #selector(prevSong), for: .touchUpInside)
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)
        slider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        shuffleButton.addTarget(self, action: #selector(toggleShuffle), for: .touchUpInside)
    }

    private func updateUIState() {
        guard currentIndex < songs.count else { return }
        let song = songs[currentIndex]
        titleLabel.text = song.title
        artistLabel.text = "GlaubeTV"
        albumImageView.image = UIImage(named: song.coverImage)
        
        let config = UIImage.SymbolConfiguration(pointSize: 32, weight: .medium)
        let icon = isPlaying ? "pause.fill" : "play.fill"
        playButton.setImage(UIImage(systemName: icon, withConfiguration: config), for: .normal)
        
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3, options: [.allowUserInteraction]) {
            self.albumImageView.transform = self.isPlaying ? .identity : CGAffineTransform(scaleX: 0.85, y: 0.85)
            self.albumImageView.alpha = self.isPlaying ? 1.0 : 0.7
        }
    }

    private func loadSong() {
        removeTimeObserver()
        AudioManager.shared.loadSong(at: currentIndex, songs: self.songs)
        updateUIState()
        setupTimeObserver()
    }

    private func setupTimeObserver() {
        removeTimeObserver()
        timeObserver = player?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 1), queue: .main) { [weak self] time in
            guard let duration = self?.player?.currentItem?.duration.seconds, duration > 0 else { return }
            let current = time.seconds
            self?.slider.value = Float(current / duration)
            self?.currentTimeLabel.text = self?.formatTime(seconds: current)
            self?.durationLabel.text = "-\(self?.formatTime(seconds: duration - current) ?? "0:00")"
        }
    }

    private func removeTimeObserver() {
        if let observer = timeObserver {
            player?.removeTimeObserver(observer)
            timeObserver = nil
        }
    }

    private func formatTime(seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }

    @objc func togglePlay() {
        AudioManager.shared.togglePlay()
        updateUIState()
    }

    @objc func nextSong() {
        if isShuffle { currentIndex = Int.random(in: 0..<songs.count) }
        else { currentIndex = (currentIndex + 1) % songs.count }
        loadSong()
    }

    @objc func prevSong() {
        if (player?.currentTime().seconds ?? 0) > 3.0 { player?.seek(to: .zero) }
        else {
            currentIndex = (currentIndex > 0) ? (currentIndex - 1) : (songs.count - 1)
            loadSong()
        }
    }

    @objc func toggleShuffle() {
        isShuffle.toggle()
        shuffleButton.tintColor = isShuffle ? .systemPink : .systemGray
    }

    @objc func volumeChanged() { player?.volume = volumeSlider.value }
    @objc func sliderChanged() {
        guard let duration = player?.currentItem?.duration.seconds else { return }
        player?.seek(to: CMTime(seconds: Float64(slider.value) * duration, preferredTimescale: 1))
    }
    @objc func songDidEnd() { nextSong() }

    deinit {
        removeTimeObserver()
        NotificationCenter.default.removeObserver(self)
    }
}
