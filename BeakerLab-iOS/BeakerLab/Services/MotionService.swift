import Foundation
import CoreMotion

/// Native iOS CoreMotion service for real-time 60Hz tilt gravity & shake acceleration.
/// Works natively offline without Safari HTTPS permission limitations.
final class MotionService: ObservableObject {
    @Published var isEnabled: Bool = false

    private let manager = CMMotionManager()
    private weak var engine: FluidSimulationEngine?

    func attach(to engine: FluidSimulationEngine) {
        self.engine = engine
    }

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion, let engine = self.engine else { return }
            // Portrait iPhone: gravity.x > 0 when tilted right, gravity.y < 0 when upright
            engine.applyMotion(
                gravityX: motion.gravity.x,
                gravityY: -motion.gravity.y,
                userAx: motion.userAcceleration.x,
                userAy: -motion.userAcceleration.y
            )
        }
        isEnabled = true
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        isEnabled = false
        engine?.gravX = 0
        engine?.gravY = 1
        engine?.targetSlope = 0
    }

    func toggle() {
        if isEnabled { stop() } else { start() }
    }
}
