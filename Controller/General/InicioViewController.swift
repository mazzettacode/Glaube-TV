import UIKit
import WebKit
import UserNotifications

class InicioViewController: UIViewController, WKNavigationDelegate {
    
    static weak var current: InicioViewController?

    private let backgroundImages: [String] = [
        "promise_placeholder", "background_1", "background_2", "background_3", "background_4",
        "background_5", "background_6", "background_7", "background_8", "background_9",
        "background_10", "background_11", "background_12", "background_13", "background_14",
        "background_15", "background_16", "background_17", "background_18", "background_19",
        "background_20"
    ]
    
    // MARK: - UI Elements
    let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    let appTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Glaube TV"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor(white: 0.1, alpha: 0.8).cgColor
        label.layer.shadowRadius = 3.0
        label.layer.shadowOpacity = 1.0
        label.layer.shadowOffset = CGSize(width: 2, height: 2)
        return label
    }()
    
    // ✅ Tagesvers (Tamaño reducido a 20)
    let tagesversTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tagesvers"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor(white: 0.1, alpha: 0.8).cgColor
        label.layer.shadowRadius = 3.0
        label.layer.shadowOpacity = 1.0
        label.layer.shadowOffset = CGSize(width: 2, height: 2)
        return label
    }()
    
    // ✅ Tageswort Live (Tamaño reducido a 20)
    let tageswortLiveTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tageswort Live"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor(white: 0.1, alpha: 0.8).cgColor
        label.layer.shadowRadius = 3.0
        label.layer.shadowOpacity = 1.0
        label.layer.shadowOffset = CGSize(width: 2, height: 2)
        return label
    }()

    lazy var youtubeButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
        button.layer.cornerRadius = 10
        button.tintColor = .red
        let youtubeIcon = UIImage(systemName: "play.circle.fill")
        let youtubeTitle = "LIVE"
        var configuration = UIButton.Configuration.filled()
        configuration.image = youtubeIcon
        configuration.title = youtubeTitle
        configuration.imagePadding = 8
        configuration.background.cornerRadius = 10
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.systemFont(ofSize: 16, weight: .heavy)
            return outgoing
        }
        button.configuration = configuration
        button.translatesAutoresizingMaskIntoConstraints = false
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.8
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        return button
    }()
    
    let youtubeWebView: WKWebView = {
        let webView = WKWebView()
        webView.backgroundColor = .black
        webView.layer.cornerRadius = 10
        webView.clipsToBounds = true
        webView.layer.shadowColor = UIColor.black.cgColor
        webView.layer.shadowOpacity = 0.5
        webView.layer.shadowOffset = CGSize(width: 0, height: 5)
        webView.layer.shadowRadius = 10
        webView.translatesAutoresizingMaskIntoConstraints = false
        return webView
    }()
    
    let shareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up.circle.fill"), for: .normal)
        button.tintColor = .systemYellow
        button.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: 28), forImageIn: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    let promiseBackgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.alpha = 0.5
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let promiseContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let quoteLabel: UILabel = {
        let label = UILabel()
        label.text = "„"
        label.textColor = .systemYellow
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let closingQuoteLabel: UILabel = {
        let label = UILabel()
        label.text = "”"
        label.textColor = .systemYellow
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let bibleVerseLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let bibleReferenceLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemYellow
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let reloadButton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "arrow.clockwise")
        button.setImage(image, for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let bannerImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "banner")
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = false
        imageView.layer.cornerRadius = 10
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private var promises: [(reference: String, text: String)] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        InicioViewController.current = self
        setupLayout()
        setupGradientBackground()
        setupPromiseBoxFonts()
        setupRandomPromiseBackground()
        loadYouTubeVideo()
        loadPromises()
        checkNotificationLaunch()
        setupDailyNotifications()
        youtubeButton.addTarget(self, action: #selector(youtubeButtonTapped), for: .touchUpInside)
        reloadButton.addTarget(self, action: #selector(reloadPromise), for: .touchUpInside)
        shareButton.addTarget(self, action: #selector(sharePromise), for: .touchUpInside)
        setupBannerAspectRatio()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = view.layer.sublayers?.first(where: { $0 is CAGradientLayer }) as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setupRandomPromiseBackground()
        if let tabBar = self.tabBarController?.tabBar {
            tabBar.isHidden = false
            tabBar.alpha = 1.0
            self.tabBarController?.view.setNeedsLayout()
        }
        startLiveButtonAnimation()
    }

    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [appTitleLabel, youtubeButton, youtubeWebView, tagesversTitleLabel, promiseContainerView, tageswortLiveTitleLabel, bannerImageView].forEach {
            contentView.addSubview($0)
        }
        
        [promiseBackgroundImageView, bibleReferenceLabel, quoteLabel, bibleVerseLabel, reloadButton, closingQuoteLabel, shareButton].forEach {
            promiseContainerView.addSubview($0)
        }

        let horizontalMargin: CGFloat = traitCollection.horizontalSizeClass == .regular ? 40 : 20
        let contentSpacing: CGFloat = traitCollection.horizontalSizeClass == .regular ? 30 : 20
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            appTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            appTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalMargin),
            
            youtubeButton.centerYAnchor.constraint(equalTo: appTitleLabel.centerYAnchor),
            youtubeButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -horizontalMargin),
            
            youtubeWebView.topAnchor.constraint(equalTo: appTitleLabel.bottomAnchor, constant: contentSpacing),
            youtubeWebView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalMargin),
            youtubeWebView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -horizontalMargin),
            youtubeWebView.heightAnchor.constraint(equalTo: youtubeWebView.widthAnchor, multiplier: 9.0/16.0),

            // Título Tagesvers (Debajo de video)
            tagesversTitleLabel.topAnchor.constraint(equalTo: youtubeWebView.bottomAnchor, constant: contentSpacing),
            tagesversTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalMargin),

            // Caja de Promesas
            promiseContainerView.topAnchor.constraint(equalTo: tagesversTitleLabel.bottomAnchor, constant: 10),
            promiseContainerView.leadingAnchor.constraint(equalTo: youtubeWebView.leadingAnchor),
            promiseContainerView.trailingAnchor.constraint(equalTo: youtubeWebView.trailingAnchor),
            promiseContainerView.heightAnchor.constraint(equalTo: promiseContainerView.widthAnchor, multiplier: 9.0/16.0),
            
            promiseBackgroundImageView.topAnchor.constraint(equalTo: promiseContainerView.topAnchor),
            promiseBackgroundImageView.bottomAnchor.constraint(equalTo: promiseContainerView.bottomAnchor),
            promiseBackgroundImageView.leadingAnchor.constraint(equalTo: promiseContainerView.leadingAnchor),
            promiseBackgroundImageView.trailingAnchor.constraint(equalTo: promiseContainerView.trailingAnchor),
            
            // ✅ Título Tageswort Live (ENTRE la caja y el banner)
            tageswortLiveTitleLabel.topAnchor.constraint(equalTo: promiseContainerView.bottomAnchor, constant: contentSpacing),
            tageswortLiveTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: horizontalMargin),

            // Banner (Debajo del título de Tageswort Live)
            bannerImageView.topAnchor.constraint(equalTo: tageswortLiveTitleLabel.bottomAnchor, constant: 10),
            bannerImageView.leadingAnchor.constraint(equalTo: promiseContainerView.leadingAnchor),
            bannerImageView.trailingAnchor.constraint(equalTo: promiseContainerView.trailingAnchor),
            bannerImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
            
            bibleReferenceLabel.topAnchor.constraint(equalTo: promiseContainerView.topAnchor, constant: 18),
            bibleReferenceLabel.leadingAnchor.constraint(equalTo: promiseContainerView.leadingAnchor, constant: 20),
            
            reloadButton.bottomAnchor.constraint(equalTo: promiseContainerView.bottomAnchor, constant: -15),
            reloadButton.trailingAnchor.constraint(equalTo: promiseContainerView.trailingAnchor, constant: -15),
            reloadButton.widthAnchor.constraint(equalToConstant: 30),
            reloadButton.heightAnchor.constraint(equalToConstant: 30),
            
            shareButton.centerYAnchor.constraint(equalTo: reloadButton.centerYAnchor),
            shareButton.trailingAnchor.constraint(equalTo: reloadButton.leadingAnchor, constant: -10),
            shareButton.widthAnchor.constraint(equalToConstant: 30),
            shareButton.heightAnchor.constraint(equalToConstant: 30),

            quoteLabel.bottomAnchor.constraint(equalTo: promiseContainerView.bottomAnchor, constant: -15),
            quoteLabel.leadingAnchor.constraint(equalTo: promiseContainerView.leadingAnchor, constant: 20),

            closingQuoteLabel.topAnchor.constraint(equalTo: promiseContainerView.topAnchor, constant: 10),
            closingQuoteLabel.trailingAnchor.constraint(equalTo: promiseContainerView.trailingAnchor, constant: -20),

            bibleVerseLabel.centerXAnchor.constraint(equalTo: promiseContainerView.centerXAnchor),
            bibleVerseLabel.centerYAnchor.constraint(equalTo: promiseContainerView.centerYAnchor),
            bibleVerseLabel.leadingAnchor.constraint(equalTo: promiseContainerView.leadingAnchor, constant: 40),
            bibleVerseLabel.trailingAnchor.constraint(equalTo: promiseContainerView.trailingAnchor, constant: -40),
        ])
    }

    private func setupBannerAspectRatio() {
        guard let bannerImage = UIImage(named: "banner") else { return }
        let imageAspectRatio = bannerImage.size.height / bannerImage.size.width
        bannerImageView.heightAnchor.constraint(equalTo: bannerImageView.widthAnchor, multiplier: imageAspectRatio).isActive = true
    }

    private func setupPromiseBoxFonts() {
        let isIPad = traitCollection.horizontalSizeClass == .regular
        bibleVerseLabel.font = UIFont.systemFont(ofSize: isIPad ? 24 : 14, weight: .bold)
        bibleReferenceLabel.font = UIFont.systemFont(ofSize: isIPad ? 18 : 12, weight: .medium)
        let quoteFontSize: CGFloat = isIPad ? 80 : 40
        quoteLabel.font = UIFont.systemFont(ofSize: quoteFontSize, weight: .bold)
        closingQuoteLabel.font = UIFont.systemFont(ofSize: quoteFontSize, weight: .bold)
    }

    @objc private func reloadPromise() {
        displayRandomPromise()
        setupRandomPromiseBackground()
    }

    @objc private func youtubeButtonTapped() {
        let appURL = URL(string: "youtube://www.youtube.com/@GlaubeTV")!
        let webURL = URL(string: "https://www.youtube.com/@GlaubeTV")!
        if UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
        } else {
            UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
        }
    }

    @objc private func sharePromise() {
        guard let reference = bibleReferenceLabel.text, let verse = bibleVerseLabel.text else { return }
        let shareText = "\"\(verse)\" - \(reference) #GlaubeTV"
        let activityViewController = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        present(activityViewController, animated: true)
    }

    private func startLiveButtonAnimation() {
        youtubeButton.layer.removeAllAnimations()
        youtubeButton.alpha = 1.0
        UIView.animate(withDuration: 0.8, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.youtubeButton.alpha = 0.4
        }, completion: nil)
    }

    private func setupDailyNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in }
    }

    private func loadPromises() {
        promises = [
            ("Jesaja 41.10", "Fürchte dich nicht, denn ich bin mit dir; weiche nicht, denn ich bin dein Gott. Ich stärke dich, ich helfe dir auch, ich halte dich durch die rechte Hand meiner Gerechtigkeit."),
            ("Philipper 4.13", "Ich vermag alles durch den, der mich mächtig macht, Christus."),
            ("Jeremia 29.11", "Denn ich weiß, was für Gedanken ich über euch habe, spricht der Herr, Gedanken des Friedens und nicht des Unheils, euch eine Zukunft und eine Hoffnung zu geben."),
            ("Psalm 23.1", "Der Herr ist mein Hirte; mir wird nichts mangeln.")
            // ... Puedes rellenar el resto de promesas aquí para que no sea tan largo este mensaje
        ]
    }

    private func displayRandomPromise() {
        if let randomPromise = promises.randomElement() {
            bibleReferenceLabel.text = randomPromise.reference
            bibleVerseLabel.text = randomPromise.text
        }
    }

    private func checkNotificationLaunch() {
        displayRandomPromise()
    }

    private func loadYouTubeVideo() {
        let videoID = "nuaA8RvRiHM"
        guard let url = URL(string: "https://www.youtube.com/embed/\(videoID)?controls=0&playsinline=1") else { return }
        youtubeWebView.load(URLRequest(url: url))
    }

    private func setupRandomPromiseBackground() {
        guard let imageName = backgroundImages.randomElement() else { return }
        promiseBackgroundImageView.image = UIImage(named: imageName)
    }
}
