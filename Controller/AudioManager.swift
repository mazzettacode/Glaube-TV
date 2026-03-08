import Foundation
import AVFoundation

class AudioManager {
    static let shared = AudioManager()
    
    var player: AVPlayer?
    var songs: [Music] = []
    var currentIndex: Int = 0
    var isPlaying = false
    
    var onSongChange: (() -> Void)?
    var onPlaybackStatusChange: ((Bool) -> Void)?
    
    private init() {}
    
    func loadSong(at index: Int, songs: [Music]) {
        self.songs = songs
        self.currentIndex = index
        
        // Detener y limpiar el player anterior antes de crear uno nuevo (Evita el crash)
        player?.pause()
        player = nil
        
        let song = songs[index]
        let cleanName = song.fileName
            .replacingOccurrences(of: ".mp3", with: "")
            .replacingOccurrences(of: ".m4a", with: "")
        
        guard let url = Bundle.main.url(forResource: cleanName, withExtension: "mp3") ??
                        Bundle.main.url(forResource: cleanName, withExtension: "m4a") else {
            print("Error: No se encontró el archivo \(cleanName)")
            return
        }
        
        player = AVPlayer(url: url)
        play()
        onSongChange?()
    }
    
    func play() {
        player?.play()
        isPlaying = true
        onPlaybackStatusChange?(true)
    }
    
    func pause() {
        player?.pause()
        isPlaying = false
        onPlaybackStatusChange?(false)
    }
    
    func togglePlay() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }
}
