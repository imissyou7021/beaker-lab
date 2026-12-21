import UIKit
import AVFoundation
import AudioToolbox

/// Native iOS Taptic Engine haptics + crisp audio feedback service.
final class FeedbackService {
    static let shared = FeedbackService()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let selectionGen = UISelectionFeedbackGenerator()
    private let notifyGen = UINotificationFeedbackGenerator()

    private init() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        selectionGen.prepare()
        notifyGen.prepare()
    }

    func playPourHaptic() {
        lightImpact.impactOccurred(intensity: 0.65)
        AudioServicesPlaySystemSound(1104)
    }

    func playPelletDropHaptic() {
        mediumImpact.impactOccurred(intensity: 0.75)
        AudioServicesPlaySystemSound(1105)
    }

    func playLightImpact() {
        lightImpact.impactOccurred(intensity: 0.8)
        AudioServicesPlaySystemSound(1103)
    }

    func playSelectionHaptic() {
        selectionGen.selectionChanged()
    }

    func playExplosionHaptic() {
        heavyImpact.impactOccurred(intensity: 1.0)
        notifyGen.notificationOccurred(.warning)
        AudioServicesPlaySystemSound(1053)
    }

    func playPrecipitateChime() {
        lightImpact.impactOccurred(intensity: 0.5)
        AudioServicesPlaySystemSound(1057)
    }
}
