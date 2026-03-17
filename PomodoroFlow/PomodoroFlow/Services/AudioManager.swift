// AudioManager.swift — PomodoroFlow
// Ambient sounds + session completion sounds
import Foundation
import AVFoundation
import AudioToolbox

final class AudioManager: NSObject {
    static let shared = AudioManager()

    private var ambientPlayer: AVAudioPlayer?
    private var isAmbientPlaying = false

    override private init() {
        super.init()
        configureAudioSession()
    }

    // MARK: - Session Sounds

    func playSessionCompleteSound() {
        guard AppSettings.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1005)
    }

    func playBreakCompleteSound() {
        guard AppSettings.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1007)
    }

    func playStartSound() {
        guard AppSettings.shared.soundEnabled else { return }
        AudioServicesPlaySystemSound(1103)
    }

    // MARK: - Ambient Sounds

    /// Start ambient audio for focus sessions. Stops during breaks.
    func startAmbient(_ sound: AmbientSound) {
        guard sound != .none else {
            stopAmbient()
            return
        }
        // Try bundled file first, fallback to looped system sound tone
        if let player = makeAmbientPlayer(for: sound) {
            stopAmbient()
            ambientPlayer = player
            ambientPlayer?.numberOfLoops = -1  // infinite loop
            ambientPlayer?.volume = 0.35
            ambientPlayer?.play()
            isAmbientPlaying = true
        }
        // If no audio file available, we silently skip — sound is optional
    }

    func stopAmbient() {
        ambientPlayer?.stop()
        ambientPlayer = nil
        isAmbientPlaying = false
    }

    func pauseAmbient() {
        ambientPlayer?.pause()
    }

    func resumeAmbient() {
        ambientPlayer?.play()
    }

    func setAmbientVolume(_ volume: Float) {
        ambientPlayer?.volume = max(0, min(1, volume))
    }

    // MARK: - Private

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers, .duckOthers]
            )
        } catch {
            // Non-fatal — ambient sound simply won't play
        }
    }

    private func makeAmbientPlayer(for sound: AmbientSound) -> AVAudioPlayer? {
        // Try bundled audio files (library.mp3, rain.mp3, cafe.mp3, whitenoise.mp3)
        let filename: String
        switch sound {
        case .none:    return nil
        case .library: filename = "library"
        case .rain:    filename = "rain"
        case .cafe:    filename = "cafe"
        case .noise:   filename = "whitenoise"
        }

        // Check bundle for audio file (mp3, m4a, wav)
        for ext in ["mp3", "m4a", "wav", "aiff"] {
            if let url = Bundle.main.url(forResource: filename, withExtension: ext) {
                return try? AVAudioPlayer(contentsOf: url)
            }
        }
        // No file found — ambient sound unavailable (graceful fallback)
        return nil
    }
}
