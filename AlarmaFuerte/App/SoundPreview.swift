import AVFoundation

/// Reproduce el sonido dentro de la app a volumen máximo (ignora el botón de silencio).
@MainActor
final class SoundPreview {
    static let shared = SoundPreview()
    private var player: AVAudioPlayer?

    func play(_ sound: AlarmSound) {
        stop()
        guard let name = sound.fileName,
              let url = Bundle.main.url(forResource: name, withExtension: nil) else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 1.0
        player?.play()
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { [weak self] in self?.stop() }
    }

    func stop() {
        player?.stop()
        player = nil
    }
}
