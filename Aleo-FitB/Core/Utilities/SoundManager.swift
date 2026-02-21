import AudioToolbox
import UIKit

/// Simple utility for playing sounds and haptics when rest timer completes.
enum SoundManager {
    /// Play a completion chime sound effect.
    static func playCompletionSound() {
        // System sound 1007 = "Tock" — a short, audible alert tone
        AudioServicesPlaySystemSound(1007)
    }

    /// Trigger a strong haptic impact feedback.
    static func playHapticFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
}
