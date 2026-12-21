import SwiftUI

// MARK: - Simulation Particle Entities
struct MetalPellet: Identifiable {
    let id = UUID()
    let metalId: String
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    let originalRadius: CGFloat
    var mol: Double
    let originalMol: Double
    var coating: Double = 0
    var coatingColor: Color? = nil
    var inLiquid: Bool = false
    var dartAngle: Double = Double.random(in: 0...(2 * .pi))
    var hitBottomSound: Bool = false
}

struct GasBubble {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var wobble: Double
}

struct GasCloud {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var ay: CGFloat = 0
    var radius: CGFloat
    var alpha: Double
    var color: Color
}

struct SparkParticle {
    var x: CGFloat
    var y: CGFloat
    var px: CGFloat
    var py: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: Double
    var color: Color
}

struct FireballPuff {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var grow: CGFloat
    var age: Double = 0
    var maxAge: Double
}

struct PrecipitateGrain {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var color: Color
    var label: String
    var settled: Bool = false
}

struct SplashDroplet {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var color: RGBAColor
}

struct FluidPlume {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var alpha: Double
    var color: RGBAColor
}

struct PourStreamState {
    var x: CGFloat
    var color: RGBAColor
    var headY: CGFloat = 0
    var tailY: CGFloat = 0
    var timer: Double = 0.62
    var phase: Double = Double.random(in: 0...(2 * .pi))
}

struct FlashBurst {
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat
    var alpha: Double
    var color: Color
}

struct ShockwaveRing {
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat
    var speed: CGFloat
    var alpha: Double
    var decay: Double
    var lineWidth: CGFloat
    var color: Color
}

struct AirComposition: Equatable {
    var n2: Double = 0.156
    var o2: Double = 0.042
    var ar: Double = 0.002
    var h2: Double = 0.0
    var co2: Double = 0.0
    var no2: Double = 0.0
    var h2o: Double = 0.0

    var total: Double { max(0.0001, n2 + o2 + ar + h2 + co2 + no2 + h2o) }
    var n2Pct: Double { (n2 / total) * 100 }
    var o2Pct: Double { (o2 / total) * 100 }
    var h2Pct: Double { (h2 / total) * 100 }
    var co2Pct: Double { (co2 / total) * 100 }
    var no2Pct: Double { (no2 / total) * 100 }
    var h2oPct: Double { (h2o / total) * 100 }
    var isH2Explosive: Bool { h2Pct >= 4.0 && h2Pct <= 74.0 && o2Pct >= 2.0 }
}

struct SubstanceEntry: Identifiable, Equatable {
    var id: String { formula }
    let formula: String
    let moles: Double
    let secondaryText: String // Gas: volume (mL/L); Liquid/Solid: mass (g)
    let barRatio: Double
    let color: Color
}

struct BeakerInventory: Equatable {
    var gases: [SubstanceEntry] = []
    var liquids: [SubstanceEntry] = []
    var solids: [SubstanceEntry] = []
}

struct SoluteAmount {
    var total: Double
    var remaining: Double
    var reacted: Double = 0
}

enum ReactionBadgeStyle {
    case reacting, passivated, exhausted, done, fire, none
}

struct EquationBannerState: Equatable {
    var badgeText: String
    var badgeStyle: ReactionBadgeStyle
    var equation: String
    var phenomenon: String
}

struct InspectCallout: Equatable {
    var x: CGFloat
    var y: CGFloat
    var title: String
    var subtitle: String
}

enum HeaterSide { case left, right }

// MARK: - Main 60FPS Fluid & Stoichiometric Simulation Engine
final class FluidSimulationEngine: ObservableObject {

    // Canvas dimensions updated by GeometryReader
    var viewportSize: CGSize = CGSize(width: 390, height: 844)

    // Published lightweight UI states (updated only when changed to preserve 60fps Canvas!)
    @Published var temperatureDisplay: Int = 25
    @Published var airComposition = AirComposition()
    @Published var isAdiabatic: Bool = false // false = natural Newton cooling toward 25°C; true = adiabatic
    @Published var inventory = BeakerInventory()
    @Published var equationBanner: EquationBannerState? = nil
    @Published var inspectCallout: InspectCallout? = nil
    @Published var toastMessage: String? = nil
    @Published var heaterOn: Bool = false
    @Published var heaterSide: HeaterSide = .left
    @Published var matchActive: Bool = false
    @Published var soundEnabled: Bool = true
    @Published var explosionShakeTrigger: Int = 0

    // High-frequency simulation state read directly by Canvas at 60fps
    var liquidVolume: Double = 0
    var targetVolume: Double = 0
    var solutes: [String: SoluteAmount] = [:]
    var waterLiquidMol: Double = 0
    var aqProducts: [String: Double] = [:]
    var solidProducts: [String: Double] = [:]
    var productNames: [String] = []
    var liquidColor = RGBAColor(r: 165, g: 215, b: 255, a: 0.24)
    var targetColor = RGBAColor(r: 165, g: 215, b: 255, a: 0.24)
    var temperature: Double = 25.0
    var air = AirComposition()
    var shockwaves: [ShockwaveRing] = []
    var fireballs: [FireballPuff] = []
    var screenFlashAlpha: Double = 0
    private var explosionCooldown: Double = 0
    private var upsideDownDuration: Double = 0
    private var airSyncAccum: Double = 0

    var pellets: [MetalPellet] = []
    var bubbles: [GasBubble] = []
    var gases: [GasCloud] = []
    var sparks: [SparkParticle] = []
    var precipitates: [PrecipitateGrain] = []
    var splashes: [SplashDroplet] = []
    var plumes: [FluidPlume] = []
    var pourStream: PourStreamState? = nil
    var flashBurst: FlashBurst? = nil

    // Wave surface solver
    let waveCount = 38
    var waveY: [Double]
    var waveVy: [Double]
    var ambientTime: Double = 0

    // Heater & Matchstick physics
    var heaterSlide: Double = 0
    var heaterGlow: Double = 0
    var matchPosition: CGPoint = CGPoint(x: 200, y: 260)
    var matchVelocity: CGVector = .zero
    var matchFlameBend: Double = 0
    var matchStrikeAge: Double = 0
    var matchDragging: Bool = false
    var matchLife: Double = 14.0
    var matchFlicker: Double = 0

    // CoreMotion tilt & shake
    var gravX: Double = 0
    var gravY: Double = 1
    var targetSlope: Double = 0
    var liquidSlope: Double = 0
    var shakeAx: Double = 0
    var shakeAy: Double = 0

    private var wasHeatThresholdCrossed = false
    private var inspectDismissTask: Task<Void, Never>?
    private var toastDismissTask: Task<Void, Never>?
    private var presetRunTask: Task<Void, Never>?

    init() {
        waveY = Array(repeating: 0, count: 38)
        waveVy = Array(repeating: 0, count: 38)
        syncInventoryNow()
    }

    // MARK: - Geometry & Fluid Property Helpers
    var beakerBottomY: CGFloat { viewportSize.height - CGFloat(heaterSlide * 38.0) }
    var maxFillHeight: CGFloat { (viewportSize.height - 38) * 0.66 }

    var liquidTopY: CGFloat {
        let ratio = min(liquidVolume / 500.0, 1.0)
        return beakerBottomY - CGFloat(ratio) * maxFillHeight
    }

    func liquidSurfaceY(at x: CGFloat) -> CGFloat {
        let tilt = (x - viewportSize.width * 0.5) * CGFloat(liquidSlope)
        let amp = 1.0 / sqrt(currentViscosity)
        let nx = Double(x / max(1, viewportSize.width))
        let microSway = (sin(ambientTime * 1.55 + nx * 4.2) * 1.85 + cos(ambientTime * 2.45 - nx * 7.0) * 0.85) * amp
        return liquidTopY + tilt + CGFloat(microSway)
    }

    func activeSolutionId(includeExhausted: Bool = false) -> String? {
        var best: String? = nil
        for (id, entry) in solutes {
            if !includeExhausted && entry.remaining <= 0.0005 { continue }
            guard let sol = ChemistryCatalog.solutions[id] else { continue }
            if let currentBest = best, let bestSol = ChemistryCatalog.solutions[currentBest] {
                if sol.priority >= bestSol.priority { best = id }
            } else {
                best = id
            }
        }
        return best
    }

    var heatCapacityKJ: Double {
        0.10 + (liquidVolume / 1000.0) * 4.184
    }

    func addAdiabaticHeatKJ(_ qKJ: Double) {
        guard qKJ > 0 else { return }
        let cap = heatCapacityKJ
        let maxT: Double = liquidVolume > 10 ? 100.0 : 800.0
        if temperature < maxT {
            let dT = qKJ / cap
            if temperature + dT <= maxT {
                temperature += dT
            } else {
                let used = (maxT - temperature) * cap
                temperature = maxT
                let excess = qKJ - used
                if waterLiquidMol > 0.01 {
                    let evap = min(waterLiquidMol, excess / 40.7)
                    waterLiquidMol = max(0, waterLiquidMol - evap)
                    air.h2o += evap
                    let volLoss = evap * 18.0
                    liquidVolume = max(0, liquidVolume - volLoss)
                    targetVolume = max(0, targetVolume - volLoss)
                }
            }
        } else if waterLiquidMol > 0.01 {
            let evap = min(waterLiquidMol, qKJ / 40.7)
            waterLiquidMol = max(0, waterLiquidMol - evap)
            air.h2o += evap
            let volLoss = evap * 18.0
            liquidVolume = max(0, liquidVolume - volLoss)
            targetVolume = max(0, targetVolume - volLoss)
        }
    }

    private static let molarMassTable: [String: Double] = [
        "H2O": 18.02, "H₂O": 18.02, "HCl": 36.46, "H2SO4": 98.08, "H₂SO₄": 98.08, "HNO3": 63.01, "HNO₃": 63.01,
        "NaOH": 40.00, "CaOH2": 74.09, "Ca(OH)₂": 74.09, "CuSO4": 159.61, "CuSO₄": 159.61, "AgNO3": 169.87, "AgNO₃": 169.87,
        "BaCl2": 208.23, "BaCl₂": 208.23, "FeCl3": 162.20, "FeCl₃": 162.20, "H2O2": 34.01, "H₂O₂": 34.01,
        "KMnO4": 158.03, "KMnO₄": 158.03, "KSCN": 97.18, "Na2CO3": 105.99, "Na₂CO₃": 105.99, "Phenol": 318.32, "酚酞": 318.32,
        "NaCl": 58.44, "Na₂SO₄": 142.04, "NaNO₃": 84.99, "KOH": 56.11, "KCl": 74.55, "K₂SO₄": 174.26,
        "MgCl₂": 95.21, "MgSO₄": 120.37, "Mg(NO₃)₂": 148.31, "AlCl₃": 133.34, "Al₂(SO₄)₃": 342.15,
        "Al(NO₃)₃": 213.00, "NaAlO₂": 81.97, "ZnCl₂": 136.30, "ZnSO₄": 161.47, "Zn(NO₃)₂": 189.36,
        "Na₂ZnO₂": 143.37, "FeCl₂": 126.75, "FeSO₄": 151.91, "Fe(NO₃)₂": 179.85, "Fe(NO₃)₃": 241.86,
        "CuCl₂": 134.45, "Cu(NO₃)₂": 187.56, "CaCl₂": 110.98, "Ca(NO₃)₂": 164.09, "Fe(SCN)₃": 230.09, "Fe₂(SO₄)₃": 399.88,
        "Ag": 107.87, "Al": 26.98, "Ca": 40.08, "Cu": 63.55, "Fe": 55.85, "K": 39.10, "Mg": 24.31, "Na": 22.99, "Zn": 65.38,
        "CaCO3": 100.09, "CaCO₃": 100.09, "CaO": 56.08, "CuO": 79.55, "Cu₂O": 143.09, "Fe2O3": 159.69, "Fe₂O₃": 159.69,
        "MnO2": 86.94, "MnO₂": 86.94, "Na2O2": 77.98, "Na₂O₂": 77.98, "NaHCO3": 84.01, "NaHCO₃": 84.01,
        "Cu(OH)₂": 97.56, "Fe(OH)₂": 89.86, "Fe(OH)₃": 106.87, "Mg(OH)₂": 58.32, "CaSO₄": 136.14, "BaSO₄": 233.39,
        "AgCl": 143.32, "AgI": 234.77, "Ag₂S": 247.80, "Ag₂CO₃": 275.75, "Ag₂O": 231.74, "MgO": 40.30,
        "PbI₂": 461.01, "PbS": 239.27, "PbCl₂": 278.10, "PbSO₄": 303.26, "BaCO₃": 197.34, "CuS": 95.61, "CuI": 190.45,
        "FeS": 87.91, "S": 32.06, "Li": 6.94, "Rb": 85.47, "Cs": 132.91, "Ba": 137.33, "Au": 196.97, "Pt": 195.08,
        "C": 12.01, "Si": 28.09, "P": 30.97, "I₂": 253.81, "Br2": 159.81, "Hg": 200.59, "C2H5OH": 46.07,
        "CH3COOH": 60.05, "HF": 20.01, "K2Cr2O7": 294.18, "KI": 166.00, "NH3H2O": 35.05, "Na2S": 78.04,
        "NaClO": 74.44, "PbNO32": 331.20, "BaOH2": 171.34, "FeSO4": 151.91, "CuCl2": 134.45, "Cr³⁺": 52.00,
        "[Cu(NH₃)₄]²⁺": 131.67, "[Ag(NH₃)₂]⁺": 141.93, "Cu₂(OH)₂CO₃": 221.11, "I₂(aq)": 253.81, "Fe₃O₄": 231.53
    ]

    private func formatGasVolume(_ mol: Double) -> String {
        let liters = mol * 0.08206 * (temperature + 273.15)
        return liters >= 1.0 ? String(format: "%.2f L", liters) : "\(Int((liters * 1000).rounded())) mL"
    }

    private func formatMass(_ mol: Double, key: String) -> String {
        let g = mol * (Self.molarMassTable[key] ?? 60.0)
        return g >= 10.0 ? String(format: "%.1f g", g) : String(format: "%.2f g", g)
    }

    func syncInventoryNow() {
        let eps = 0.0005
        let gases: [SubstanceEntry] = [
            SubstanceEntry(formula: "N₂ (g)", moles: air.n2, secondaryText: "\(formatGasVolume(air.n2)) (\(String(format: "%.1f%%", air.n2Pct)))", barRatio: air.n2Pct / 100, color: .gray),
            SubstanceEntry(formula: "O₂ (g)", moles: air.o2, secondaryText: "\(formatGasVolume(air.o2)) (\(String(format: "%.1f%%", air.o2Pct)))", barRatio: air.o2Pct / 100, color: .cyan),
            SubstanceEntry(formula: "H₂ (g)", moles: air.h2, secondaryText: "\(formatGasVolume(air.h2)) (\(String(format: "%.1f%%", air.h2Pct)))", barRatio: air.h2Pct / 100, color: air.isH2Explosive ? .orange : .mint),
            SubstanceEntry(formula: "CO₂ (g)", moles: air.co2, secondaryText: "\(formatGasVolume(air.co2)) (\(String(format: "%.1f%%", air.co2Pct)))", barRatio: air.co2Pct / 100, color: .purple),
            SubstanceEntry(formula: "NO₂ (g)", moles: air.no2, secondaryText: "\(formatGasVolume(air.no2)) (\(String(format: "%.1f%%", air.no2Pct)))", barRatio: air.no2Pct / 100, color: Color(red: 0.92, green: 0.35, blue: 0.05)),
            SubstanceEntry(formula: "H₂O (g)", moles: air.h2o, secondaryText: "\(formatGasVolume(air.h2o)) (\(String(format: "%.1f%%", air.h2oPct)))", barRatio: air.h2oPct / 100, color: .white.opacity(0.85))
        ].filter { $0.moles >= eps }

        var liquids: [SubstanceEntry] = []
        if waterLiquidMol >= eps || !solutes.isEmpty {
            let dep = waterLiquidMol < eps
            liquids.append(SubstanceEntry(formula: "H₂O (l)", moles: dep ? 0 : waterLiquidMol, secondaryText: dep ? "已耗尽" : formatMass(waterLiquidMol, key: "H2O"), barRatio: dep ? 0 : min(1, waterLiquidMol / 10.0), color: dep ? .gray : .cyan))
        }
        for (id, entry) in solutes.sorted(by: { $0.key < $1.key }) where id != "H2O" {
            if let sol = ChemistryCatalog.solutions[id] {
                let dep = entry.remaining < eps
                liquids.append(SubstanceEntry(formula: "\(sol.formula) (aq)", moles: dep ? 0 : entry.remaining, secondaryText: dep ? "已耗尽" : formatMass(entry.remaining, key: id), barRatio: dep ? 0 : min(1, entry.remaining / 0.5), color: dep ? .gray : .blue))
            }
        }
        for (f, m) in aqProducts.sorted(by: { $0.key < $1.key }) {
            let dep = m < eps
            liquids.append(SubstanceEntry(formula: "\(f) (aq)", moles: dep ? 0 : m, secondaryText: dep ? "已耗尽" : formatMass(m, key: f), barRatio: dep ? 0 : min(1, m / 0.5), color: dep ? .gray : .green))
        }

        var solidMap: [String: Double] = [:]
        for p in pellets {
            let sym = ChemistryCatalog.metals[p.metalId]?.symbol ?? p.metalId
            solidMap[sym, default: 0] += max(0, p.mol)
        }
        for (f, m) in solidProducts { solidMap[f, default: 0] += max(0, m) }
        let solids = solidMap.sorted(by: { $0.key < $1.key })
            .map {
                let dep = $0.value < eps
                return SubstanceEntry(formula: "\($0.key) (s)", moles: dep ? 0 : $0.value, secondaryText: dep ? "已耗尽" : formatMass($0.value, key: $0.key), barRatio: dep ? 0 : min(1, $0.value / 0.3), color: dep ? .gray : .yellow)
            }

        airComposition = air
        inventory = BeakerInventory(gases: gases, liquids: liquids, solids: solids)
    }

    var currentViscosity: Double {
        guard let id = activeSolutionId(includeExhausted: true),
              let sol = ChemistryCatalog.solutions[id] else { return 1.0 }
        return sol.viscosity
    }

    var currentDensity: Double {
        guard let id = activeSolutionId(includeExhausted: true),
              let sol = ChemistryCatalog.solutions[id] else { return 1.0 }
        return sol.density
    }

    func disturbWave(normalizedX: Double, force: Double) {
        let idx = max(1, min(waveCount - 2, Int((normalizedX * Double(waveCount - 1)).rounded())))
        waveVy[idx] += force
        if idx > 1 { waveVy[idx - 1] += force * 0.62 }
        if idx < waveCount - 2 { waveVy[idx + 1] += force * 0.62 }
        if idx > 2 { waveVy[idx - 2] += force * 0.25 }
        if idx < waveCount - 3 { waveVy[idx + 2] += force * 0.25 }
    }

    // Strict capacity limits (must react/consume before adding more!)
    let maxLiquidVolume: Double = 480.0
    let maxSolidMoles: Double = 0.60

    var currentSolidMoles: Double {
        pellets.reduce(0) { $0 + $1.mol }
    }

    // MARK: - User Actions
    func addSolution(_ id: String) {
        guard let sol = ChemistryCatalog.solutions[id] else { return }
        let addVol = 120.0
        if targetVolume + addVol > maxLiquidVolume + 10 {
            showToast("溶液已达上限 (\(Int(maxLiquidVolume)) mL)，需等反应消耗或清空后再加")
            return
        }

        if soundEnabled { FeedbackService.shared.playPourHaptic() }
        let prevVol = targetVolume
        let cOld = heatCapacityKJ
        let cAdd = (addVol / 1000.0) * 4.184
        temperature = (cOld * temperature + cAdd * 25.0) / (cOld + cAdd)

        targetVolume = min(maxLiquidVolume, targetVolume + addVol)
        waterLiquidMol += sol.waterMolPerPour

        if var existing = solutes[id] {
            existing.total += sol.molPerPour
            existing.remaining += sol.molPerPour
            solutes[id] = existing
        } else {
            solutes[id] = SoluteAmount(total: sol.molPerPour, remaining: sol.molPerPour)
        }

        if prevVol < 10 {
            liquidColor = sol.color
            targetColor = sol.color
        } else {
            let weight = id == "CuSO4" ? 0.72 : 0.45
            targetColor = targetColor.interpolated(to: sol.color, progress: weight)
        }

        pourStream = PourStreamState(
            x: viewportSize.width * CGFloat.random(in: 0.44...0.56),
            color: sol.color
        )

        // Exhaustive Solution-Solution Reaction Engine (synced with index.html!)
        func hasSol(_ k: String) -> Bool { (solutes[k]?.remaining ?? 0) > 0.001 }
        func consumeSol(_ k: String, _ amt: Double) {
            if var e = solutes[k] {
                e.remaining = max(0, e.remaining - amt)
                e.reacted += amt
                solutes[k] = e
            }
        }
        func firstSol(_ keys: [String]) -> String? { keys.first { hasSol($0) } }

        // 1. FeCl3 + KSCN (血红色)
        if hasSol("FeCl3") && hasSol("KSCN") {
            let rx = min(solutes["FeCl3"]!.remaining, solutes["KSCN"]!.remaining / 3)
            consumeSol("FeCl3", rx); consumeSol("KSCN", rx * 3)
            aqProducts["Fe(SCN)₃", default: 0] += rx
            targetColor = RGBAColor(r: 185, g: 18, b: 28, a: 0.78)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "FeCl₃ + 3KSCN = Fe(SCN)₃ + 3KCl", phenomenon: "Fe³⁺ 检验：溶液瞬间变为深血红色！")
        }
        // 2. FeSO4 + Base -> White Fe(OH)2↓ -> Gray-Green -> Reddish-Brown Fe(OH)3↓!
        if hasSol("FeSO4"), let bk = firstSol(["NaOH", "KOH", "BaOH2", "CaOH2", "NH3H2O"]) {
            let rx = min(solutes["FeSO4"]!.remaining, solutes[bk]!.remaining * 0.5)
            consumeSol("FeSO4", rx); consumeSol(bk, rx * 2)
            solidProducts["Fe(OH)₂", default: 0] += rx
            for _ in 0..<40 { spawnPrecipitate(color: Color(white: 0.94), label: "白色氢氧化亚铁沉淀 (Fe(OH)₂)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Fe²⁺ + 2OH⁻ = Fe(OH)₂↓", phenomenon: "先生成白色絮状 Fe(OH)₂ 沉淀，正被空气中 O₂ 氧化为灰绿色→红褐色…")
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 1_100_000_000)
                guard let self, (self.solidProducts["Fe(OH)₂"] ?? 0) > 0.0004 else { return }
                for idx in self.precipitates.indices where self.precipitates[idx].label.contains("Fe(OH)₂") {
                    self.precipitates[idx].color = Color(red: 0.39, green: 0.45, blue: 0.55)
                }
                try? await Task.sleep(nanoseconds: 1_300_000_000)
                let oxMol = self.solidProducts["Fe(OH)₂"] ?? 0
                guard oxMol > 0.0004 && self.air.o2 > 0.0004 else { return }
                self.air.o2 = max(0, self.air.o2 - min(self.air.o2, oxMol * 0.25))
                self.solidProducts["Fe(OH)₂"] = 0
                self.solidProducts["Fe(OH)₃", default: 0] += oxMol
                for idx in self.precipitates.indices where self.precipitates[idx].label.contains("Fe(OH)₂") {
                    self.precipitates[idx].color = Color(red: 0.60, green: 0.20, blue: 0.07)
                    self.precipitates[idx].label = "红褐色氢氧化铁沉淀 (Fe(OH)₃)"
                }
                self.equationBanner = EquationBannerState(badgeText: "反应已完成", badgeStyle: .done, equation: "4Fe(OH)₂ + O₂ + 2H₂O = 4Fe(OH)₃", phenomenon: "白色沉淀迅速经灰绿色最终变为红褐色氢氧化铁！")
                self.syncInventoryNow()
            }
        }
        // 3. Cu2+ + NH3·H2O (深蓝铜氨络合) / Strong Bases (蓝色 Cu(OH)2↓) / Na2S (CuS↓) / KI (CuI↓+I2) / Na2CO3
        if let ck = firstSol(["CuSO4", "CuCl2"]), hasSol("NH3H2O") {
            let rx = min(solutes[ck]!.remaining, solutes["NH3H2O"]!.remaining * 0.25)
            consumeSol(ck, rx); consumeSol("NH3H2O", rx * 4)
            aqProducts["[Cu(NH₃)₄]²⁺", default: 0] += rx
            targetColor = RGBAColor(r: 29, g: 78, b: 216, a: 0.80)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Cu²⁺ + 4NH₃·H₂O = [Cu(NH₃)₄]²⁺ + 4H₂O", phenomenon: "先产生蓝色沉淀，过量氨水使其络合溶解为瑰丽的深蓝色溶液！")
        }
        if let ck = firstSol(["CuSO4", "CuCl2"]), let bk = firstSol(["NaOH", "KOH", "BaOH2", "CaOH2"]) {
            let rx = min(solutes[ck]!.remaining, solutes[bk]!.remaining * 0.5)
            consumeSol(ck, rx); consumeSol(bk, rx * 2)
            solidProducts["Cu(OH)₂", default: 0] += rx
            if ck == "CuSO4" && bk == "BaOH2" { solidProducts["BaSO₄", default: 0] += rx }
            addAdiabaticHeatKJ(rx * 52.0)
            for _ in 0..<40 { spawnPrecipitate(color: Color(red: 0.22, green: 0.74, blue: 0.97), label: "氢氧化铜沉淀 (Cu(OH)₂)", fromMid: true) }
            targetColor = RGBAColor(r: 110, g: 195, b: 250, a: 0.30)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Cu²⁺ + 2OH⁻ = Cu(OH)₂↓", phenomenon: "溶液中立刻生成蓝色絮状氢氧化铜沉淀！")
        }
        if let ck = firstSol(["CuSO4", "CuCl2"]), hasSol("Na2S") {
            let rx = min(solutes[ck]!.remaining, solutes["Na2S"]!.remaining)
            consumeSol(ck, rx); consumeSol("Na2S", rx)
            solidProducts["CuS", default: 0] += rx
            for _ in 0..<42 { spawnPrecipitate(color: .black, label: "黑色硫化铜沉淀 (CuS)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Cu²⁺ + S²⁻ = CuS↓", phenomenon: "溶液中立刻生成大量漆黑的硫化铜沉淀！")
        }
        if let ck = firstSol(["CuSO4", "CuCl2"]), hasSol("KI") {
            let rx = min(solutes[ck]!.remaining * 0.5, solutes["KI"]!.remaining * 0.25)
            consumeSol(ck, rx * 2); consumeSol("KI", rx * 4)
            solidProducts["CuI", default: 0] += rx * 2
            aqProducts["I₂(aq)", default: 0] += rx
            targetColor = RGBAColor(r: 168, g: 78, b: 22, a: 0.72)
            for _ in 0..<38 { spawnPrecipitate(color: .white, label: "白色碘化亚铜沉淀 (CuI)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2Cu²⁺ + 4I⁻ = 2CuI↓ + I₂", phenomenon: "氧化还原沉淀：析出白色碘化亚铜沉淀与棕黄色单质碘！")
        }
        if let ck = firstSol(["CuSO4", "CuCl2"]), hasSol("Na2CO3") {
            let rx = min(solutes[ck]!.remaining, solutes["Na2CO3"]!.remaining) * 0.5
            consumeSol(ck, rx * 2); consumeSol("Na2CO3", rx * 2)
            solidProducts["Cu₂(OH)₂CO₃", default: 0] += rx
            air.co2 += rx
            for _ in 0..<40 { spawnPrecipitate(color: .teal, label: "浅蓝绿碱式碳酸铜 (Cu₂(OH)₂CO₃)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2Cu²⁺ + 2CO₃²⁻ + H₂O = Cu₂(OH)₂CO₃↓ + CO₂↑", phenomenon: "双水解反应：生成浅蓝绿碱式碳酸铜沉淀并放出 CO₂ 气泡！")
        }
        // 4. FeCl3 + Base / Na2CO3 / H2O2 / KI / Na2S
        if hasSol("FeCl3"), let bk = firstSol(["NaOH", "KOH", "BaOH2", "CaOH2", "NH3H2O"]) {
            let rx = min(solutes["FeCl3"]!.remaining, solutes[bk]!.remaining / 3)
            consumeSol("FeCl3", rx); consumeSol(bk, rx * 3)
            solidProducts["Fe(OH)₃", default: 0] += rx
            addAdiabaticHeatKJ(rx * 78)
            for _ in 0..<42 { spawnPrecipitate(color: Color(red: 0.60, green: 0.20, blue: 0.07), label: "红褐色氢氧化铁沉淀 (Fe(OH)₃)", fromMid: true) }
            targetColor = RGBAColor(r: 200, g: 215, b: 232, a: 0.30)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Fe³⁺ + 3OH⁻ = Fe(OH)₃↓", phenomenon: "溶液中立刻生成大量红褐色絮状氢氧化铁沉淀！")
        }
        if hasSol("FeCl3") && hasSol("Na2CO3") {
            let rx = min(solutes["FeCl3"]!.remaining / 2, solutes["Na2CO3"]!.remaining / 3)
            consumeSol("FeCl3", rx * 2); consumeSol("Na2CO3", rx * 3)
            solidProducts["Fe(OH)₃", default: 0] += rx * 2
            air.co2 += rx * 3
            for _ in 0..<40 { spawnPrecipitate(color: Color(red: 0.60, green: 0.20, blue: 0.07), label: "红褐色氢氧化铁沉淀 (Fe(OH)₃)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2Fe³⁺ + 3CO₃²⁻ + 3H₂O = 2Fe(OH)₃↓ + 3CO₂↑", phenomenon: "双水解反应：同时产生红褐色沉淀与大量 CO₂ 气泡！")
        }
        if hasSol("FeCl3") && hasSol("H2O2") {
            let rx = solutes["H2O2"]!.remaining
            consumeSol("H2O2", rx)
            air.o2 += rx * 0.5
            waterLiquidMol += rx
            addAdiabaticHeatKJ(rx * 98)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2H₂O₂ =(FeCl₃) 2H₂O + O₂↑", phenomenon: "Fe³⁺ 催化双氧水迅速分解，喷涌大量氧气气泡并放热！")
        }
        if hasSol("FeCl3") && hasSol("KI") {
            let rx = min(solutes["FeCl3"]!.remaining, solutes["KI"]!.remaining)
            consumeSol("FeCl3", rx); consumeSol("KI", rx)
            aqProducts["FeCl₂", default: 0] += rx
            aqProducts["I₂(aq)", default: 0] += rx * 0.5
            targetColor = RGBAColor(r: 168, g: 72, b: 18, a: 0.78)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2Fe³⁺ + 2I⁻ = 2Fe²⁺ + I₂", phenomenon: "Fe³⁺ 将 I⁻ 氧化为单质碘，溶液变为深棕红色！")
        }
        // 5. Golden Rain Pb(NO3)2 + KI / Na2S / Cl- / SO42-
        if hasSol("PbNO32") && hasSol("KI") {
            let rx = min(solutes["PbNO32"]!.remaining, solutes["KI"]!.remaining * 0.5)
            consumeSol("PbNO32", rx); consumeSol("KI", rx * 2)
            solidProducts["PbI₂", default: 0] += rx
            for _ in 0..<46 { spawnPrecipitate(color: .yellow, label: "金黄色碘化铅沉淀 (PbI₂)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Pb(NO₃)₂ + 2KI = PbI₂↓ + 2KNO₃", phenomenon: "黄金雨反应！溶液中飘落耀眼的金黄色碘化铅晶体沉淀！")
        }
        if hasSol("PbNO32") && hasSol("Na2S") {
            let rx = min(solutes["PbNO32"]!.remaining, solutes["Na2S"]!.remaining)
            consumeSol("PbNO32", rx); consumeSol("Na2S", rx)
            solidProducts["PbS", default: 0] += rx
            for _ in 0..<42 { spawnPrecipitate(color: .black, label: "黑色硫化铅沉淀 (PbS)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Pb²⁺ + S²⁻ = PbS↓", phenomenon: "溶液中立刻生成漆黑的硫化铅沉淀！")
        }
        // 6. Ba2+ + SO42- / CO32- & Ag+ + Cl-/I-/S2-/OH-/NH3
        if let bak = firstSol(["BaCl2", "BaOH2"]), let sk = firstSol(["H2SO4", "CuSO4", "FeSO4"]) {
            let rx = min(solutes[bak]!.remaining, solutes[sk]!.remaining)
            consumeSol(bak, rx); consumeSol(sk, rx)
            solidProducts["BaSO₄", default: 0] += rx
            addAdiabaticHeatKJ(rx * 26)
            for _ in 0..<42 { spawnPrecipitate(color: .white, label: "白色硫酸钡沉淀 (BaSO₄)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Ba²⁺ + SO₄²⁻ = BaSO₄↓", phenomenon: "SO₄²⁻ 检验：立刻生成不溶于酸的白色硫酸钡沉淀！")
        }
        if let bak = firstSol(["BaCl2", "BaOH2"]), hasSol("Na2CO3") {
            let rx = min(solutes[bak]!.remaining, solutes["Na2CO3"]!.remaining)
            consumeSol(bak, rx); consumeSol("Na2CO3", rx)
            solidProducts["BaCO₃", default: 0] += rx
            for _ in 0..<40 { spawnPrecipitate(color: .white, label: "白色碳酸钡沉淀 (BaCO₃)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Ba²⁺ + CO₃²⁻ = BaCO₃↓", phenomenon: "溶液中生成大量白色碳酸钡沉淀！")
        }
        if hasSol("AgNO3") && hasSol("KI") {
            let rx = min(solutes["AgNO3"]!.remaining, solutes["KI"]!.remaining)
            consumeSol("AgNO3", rx); consumeSol("KI", rx)
            solidProducts["AgI", default: 0] += rx
            for _ in 0..<42 { spawnPrecipitate(color: .yellow, label: "黄色碘化银沉淀 (AgI)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Ag⁺ + I⁻ = AgI↓", phenomenon: "I⁻ 检验：立刻生成不溶于硝酸的黄色碘化银沉淀！")
        }
        if hasSol("AgNO3"), let clk = firstSol(["HCl", "BaCl2", "CuCl2", "FeCl3"]) {
            let rx = min(solutes["AgNO3"]!.remaining, solutes[clk]!.remaining)
            consumeSol("AgNO3", rx); consumeSol(clk, rx)
            solidProducts["AgCl", default: 0] += rx
            addAdiabaticHeatKJ(rx * 65)
            for _ in 0..<42 { spawnPrecipitate(color: .white, label: "白色氯化银沉淀 (AgCl)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Ag⁺ + Cl⁻ = AgCl↓", phenomenon: "Cl⁻ 检验：立刻生成白色凝乳状氯化银沉淀！")
        }
        if hasSol("AgNO3") && hasSol("NH3H2O") {
            let rx = min(solutes["AgNO3"]!.remaining, solutes["NH3H2O"]!.remaining * 0.5)
            consumeSol("AgNO3", rx); consumeSol("NH3H2O", rx * 2)
            aqProducts["[Ag(NH₃)₂]⁺", default: 0] += rx
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Ag⁺ + 2NH₃·H₂O = [Ag(NH₃)₂]⁺ + 2H₂O", phenomenon: "配制银氨溶液（托伦试剂）：过量氨水使沉淀络合变澄清！")
        }
        // 7. Na2CO3 + Ca(OH)2 / Acids & Na2S + Acids
        if hasSol("Na2CO3") && hasSol("CaOH2") {
            let rx = min(solutes["Na2CO3"]!.remaining, solutes["CaOH2"]!.remaining)
            consumeSol("Na2CO3", rx); consumeSol("CaOH2", rx)
            solidProducts["CaCO₃", default: 0] += rx
            aqProducts["NaOH", default: 0] += rx * 2
            for _ in 0..<40 { spawnPrecipitate(color: .white, label: "白色碳酸钙沉淀 (CaCO₃)", fromMid: true) }
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Na₂CO₃ + Ca(OH)₂ = CaCO₃↓ + 2NaOH", phenomenon: "工业苛化法制烧碱：生成大量白色碳酸钙沉淀！")
        }
        if hasSol("Na2CO3"), let ak = firstSol(["HCl", "H2SO4", "HNO3", "CH3COOH", "HF"]) {
            let rx = min(solutes["Na2CO3"]!.remaining, solutes[ak]!.remaining * 0.5)
            consumeSol("Na2CO3", rx); consumeSol(ak, rx * 2)
            air.co2 += rx
            waterLiquidMol += rx
            addAdiabaticHeatKJ(rx * 18)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "CO₃²⁻ + 2H⁺ = H₂O + CO₂↑", phenomenon: "碳酸钠遇酸剧烈冒泡，喷涌大量 CO₂ 气体！")
        }
        if hasSol("Na2S"), let ak = firstSol(["HCl", "H2SO4", "HNO3", "CH3COOH"]) {
            let rx = min(solutes["Na2S"]!.remaining, solutes[ak]!.remaining * 0.5)
            consumeSol("Na2S", rx); consumeSol(ak, rx * 2)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "S²⁻ + 2H⁺ = H₂S↑", phenomenon: "硫化钠遇酸剧烈冒泡，放出臭鸡蛋气味的硫化氢气体！")
        }
        // 8. Redox: KMnO4, K2Cr2O7, NaClO, Br2, H2O2, Hg
        if hasSol("KMnO4") && hasSol("H2O2") {
            let rx = min(solutes["KMnO4"]!.remaining, solutes["H2O2"]!.remaining * 0.4)
            consumeSol("KMnO4", rx); consumeSol("H2O2", rx * 2.5)
            air.o2 += rx * 2.5
            addAdiabaticHeatKJ(rx * 220)
            targetColor = RGBAColor(r: 195, g: 224, b: 248, a: 0.30)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2MnO₄⁻ + 5H₂O₂ + 6H⁺ = 2Mn²⁺ + 5O₂↑ + 8H₂O", phenomenon: "强氧化还原：深紫红色高锰酸钾迅速褪色并喷涌大量氧气！")
        }
        if hasSol("KMnO4") && hasSol("FeSO4") {
            let rx = min(solutes["KMnO4"]!.remaining, solutes["FeSO4"]!.remaining * 0.2)
            consumeSol("KMnO4", rx); consumeSol("FeSO4", rx * 5)
            aqProducts["Fe³⁺", default: 0] += rx * 5
            targetColor = RGBAColor(r: 218, g: 152, b: 32, a: 0.54)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "MnO₄⁻ + 5Fe²⁺ + 8H⁺ = Mn²⁺ + 5Fe³⁺ + 4H₂O", phenomenon: "深紫红色高锰酸钾褪色，浅绿亚铁被氧化为棕黄色 Fe³⁺！")
        }
        if hasSol("K2Cr2O7") && hasSol("C2H5OH") {
            let rx = min(solutes["K2Cr2O7"]!.remaining, solutes["C2H5OH"]!.remaining * 0.35)
            consumeSol("K2Cr2O7", rx); consumeSol("C2H5OH", rx * 2)
            aqProducts["Cr³⁺", default: 0] += rx * 2
            targetColor = RGBAColor(r: 16, g: 165, b: 132, a: 0.72)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "2Cr₂O₇²⁻ + 3C₂H₅OH + 16H⁺ = 4Cr³⁺ + 3CH₃COOH + 11H₂O", phenomenon: "酒驾酒精检测原理：橙红色重铬酸钾被乙醇还原为蓝绿色 Cr³⁺！")
        }
        if hasSol("K2Cr2O7"), let bk = firstSol(["NaOH", "KOH"]) {
            let rx = min(solutes["K2Cr2O7"]!.remaining, solutes[bk]!.remaining * 0.5)
            consumeSol("K2Cr2O7", rx); consumeSol(bk, rx * 2)
            targetColor = RGBAColor(r: 250, g: 204, b: 21, a: 0.66)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Cr₂O₇²⁻(橙) + 2OH⁻ ⇌ 2CrO₄²⁻(黄) + H₂O", phenomenon: "化学平衡移动：橙红色重铬酸钾遇碱立刻变为鲜黄色！")
        }
        if hasSol("NaClO") && hasSol("HCl") {
            let rx = min(solutes["NaClO"]!.remaining, solutes["HCl"]!.remaining * 0.5)
            consumeSol("NaClO", rx); consumeSol("HCl", rx * 2)
            addAdiabaticHeatKJ(rx * 55)
            equationBanner = EquationBannerState(badgeText: "危险产气", badgeStyle: .fire, equation: "NaClO + 2HCl = NaCl + Cl₂↑ + H₂O", phenomenon: "⚠️ 84 消毒液遇盐酸剧烈反应，涌出大量黄绿色刺激性氯气！")
        }
        if hasSol("NaClO") && hasSol("H2O2") {
            let rx = min(solutes["NaClO"]!.remaining, solutes["H2O2"]!.remaining)
            consumeSol("NaClO", rx); consumeSol("H2O2", rx)
            air.o2 += rx
            addAdiabaticHeatKJ(rx * 165)
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "NaClO + H₂O₂ = NaCl + O₂↑ + H₂O", phenomenon: "84 消毒液与双氧水瞬间剧烈反应，喷涌出大量氧气气泡！")
        }
        if hasSol("Br2"), let rk = firstSol(["KI", "Na2S", "FeSO4", "NaOH", "KOH"]) {
            let rx = min(solutes["Br2"]!.remaining, solutes[rk]!.remaining * 0.5)
            consumeSol("Br2", rx); consumeSol(rk, rx * 2)
            if rk == "KI" {
                aqProducts["I₂(aq)", default: 0] += rx
                targetColor = RGBAColor(r: 162, g: 68, b: 16, a: 0.76)
                equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Br₂ + 2KI = 2KBr + I₂", phenomenon: "卤素置换：溴置换出单质碘，溶液呈棕黄色！")
            } else if rk == "Na2S" {
                solidProducts["S", default: 0] += rx
                for _ in 0..<36 { spawnPrecipitate(color: .yellow, label: "淡黄色硫粉 (S)", fromMid: true) }
                targetColor = RGBAColor(r: 206, g: 224, b: 242, a: 0.32)
                equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Br₂ + S²⁻ = 2Br⁻ + S↓", phenomenon: "红棕色溴水褪色并析出淡黄色硫单质沉淀！")
            } else {
                targetColor = rk == "FeSO4" ? RGBAColor(r: 218, g: 148, b: 28, a: 0.58) : RGBAColor(r: 202, g: 226, b: 248, a: 0.28)
                equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: rk == "FeSO4" ? "Br₂ + 2Fe²⁺ = 2Br⁻ + 2Fe³⁺" : "Br₂ + 2OH⁻ = Br⁻ + BrO⁻ + H₂O", phenomenon: "液溴发生氧化还原反应，深红棕色迅速褪去！")
            }
        }
        if hasSol("Hg") && hasSol("HNO3") {
            let rx = min(solutes["Hg"]!.remaining, solutes["HNO3"]!.remaining * 0.25)
            consumeSol("Hg", rx); consumeSol("HNO3", rx * 4)
            air.no2 += rx * 2
            equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "Hg + 4HNO₃(浓) = Hg(NO₃)₂ + 2NO₂↑ + 2H₂O", phenomenon: "液态水银溶于浓硝酸，涌出大量红棕色二氧化氮气体！")
        }
        // 9. General Acid-Base Neutralization
        if let bk = firstSol(["NaOH", "KOH", "BaOH2", "CaOH2", "NH3H2O"]),
           let ak = firstSol(["HCl", "H2SO4", "HNO3", "CH3COOH", "HF"]) {
            let rx = min(solutes[bk]!.remaining, solutes[ak]!.remaining)
            consumeSol(bk, rx); consumeSol(ak, rx)
            waterLiquidMol += rx
            addAdiabaticHeatKJ(rx * 57.3)
            equationBanner = EquationBannerState(badgeText: "反应已完成", badgeStyle: .done, equation: "H⁺ + OH⁻ = H₂O", phenomenon: String(format: "酸碱中和反应放热 %.1f kJ，溶液明显升温！", rx * 57.3))
        }
        // 10. Phenolphthalein indicator check
        if solutes["Phenol"] != nil {
            let isAlk = hasSol("NaOH") || hasSol("KOH") || hasSol("BaOH2") || hasSol("CaOH2") || hasSol("NH3H2O") || hasSol("Na2CO3") || (aqProducts["NaOH"] ?? 0) > 0.002
            if isAlk {
                targetColor = RGBAColor(r: 236, g: 42, b: 138, a: 0.62)
                if id == "Phenol" {
                    equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: "酚酞 + OH⁻ → 玫红色", phenomenon: "酸碱指示剂：碱性溶液使无色酚酞瞬间变为艳丽玫红色！")
                }
            } else {
                targetColor = RGBAColor(r: 196, g: 224, b: 248, a: 0.26)
            }
        }

        evaluateReactions()
        syncInventoryNow()
    }

    func addMetal(_ id: String) {
        guard let m = ChemistryCatalog.metals[id] else { return }
        let addMol = Double(m.dropCount) * m.molPerPellet
        if currentSolidMoles + addMol > maxSolidMoles + 0.001 {
            showToast(String(format: "固体已达上限 (%.2f mol)，需等反应消耗后再加", maxSolidMoles))
            return
        }
        if soundEnabled { FeedbackService.shared.playPelletDropHaptic() }
        for i in 0..<m.dropCount {
            let offsetX = CGFloat.random(in: -0.28...0.28) * viewportSize.width
            pellets.append(MetalPellet(
                metalId: id,
                x: viewportSize.width * 0.5 + offsetX,
                y: 90 - CGFloat(i) * 24 - CGFloat.random(in: 0...14),
                vx: CGFloat.random(in: -22...22),
                vy: CGFloat.random(in: 60...110),
                radius: m.pelletRadius,
                originalRadius: m.pelletRadius,
                mol: m.molPerPellet,
                originalMol: m.molPerPellet
            ))
        }
        evaluateReactions(priorityMetalId: id)
        syncInventoryNow()
    }

    func setHeater(_ on: Bool, side: HeaterSide) {
        heaterOn = on
        heaterSide = side
        if soundEnabled { FeedbackService.shared.playSelectionHaptic() }
        showToast(on ? "加热丝已开启，正在升温" : "加热丝已收起")
    }

    func toggleMatch(_ force: Bool? = nil) {
        let next = force ?? !matchActive
        matchActive = next
        if next {
            matchPosition = CGPoint(x: viewportSize.width * 0.56, y: min(viewportSize.height * 0.42, liquidTopY - 55))
            matchVelocity = .zero
            matchFlameBend = 0
            matchStrikeAge = 0
            matchLife = 14.0
            if soundEnabled { FeedbackService.shared.playLightImpact() }
            for i in 0..<14 {
                let ang = Double.random(in: 0...(2 * .pi))
                let spd = Double.random(in: 40...150)
                sparks.append(SparkParticle(
                    x: matchPosition.x, y: matchPosition.y,
                    px: matchPosition.x, py: matchPosition.y,
                    vx: CGFloat(cos(ang) * spd), vy: CGFloat(sin(ang) * spd - 40),
                    life: Double.random(in: 0.18...0.36),
                    color: i % 2 == 0 ? .yellow : .orange
                ))
            }
            showToast("火柴已划燃，拖动火柴靠近气体或金属")
        }
    }

    func addGas(_ id: String) {
        guard let g = ChemistryCatalog.gases.first(where: { $0.id == id }) else { return }
        switch id {
        case "H2": air.h2 += g.molPerShot
        case "O2": air.o2 += g.molPerShot
        case "CO2": air.co2 += g.molPerShot
        case "NO2": air.no2 += g.molPerShot
        case "N2": air.n2 += g.molPerShot
        default: break
        }
        let heavySet: Set<String> = ["O2", "O3", "F2", "Cl2", "CO2", "SO2", "H2S", "HCl_g", "NO", "NO2", "Ar", "Kr", "Xe"]
        let lightSet: Set<String> = ["H2", "He", "Ne", "NH3", "CH4", "C2H2"]
        let buoyAy: CGFloat = lightSet.contains(id) ? -85 : (heavySet.contains(id) ? 95 : 0)
        let initVy: CGFloat = lightSet.contains(id) ? -34 : (heavySet.contains(id) ? 32 : 0)
        for _ in 0..<16 {
            gases.append(GasCloud(
                x: CGFloat.random(in: viewportSize.width * 0.22 ... viewportSize.width * 0.78),
                y: CGFloat.random(in: 220...320),
                vx: CGFloat.random(in: -28...28),
                vy: initVy,
                ay: buoyAy,
                radius: CGFloat.random(in: 18...34),
                alpha: 0.65,
                color: g.cloudColor
            ))
        }
        if id == "NO" && air.o2 > 0.002 {
            let rx = min(g.molPerShot, air.o2 * 2)
            air.o2 = max(0, air.o2 - rx * 0.5)
            air.no2 += rx
            equationBanner = EquationBannerState(
                badgeText: "反应进行中",
                badgeStyle: .reacting,
                equation: "2NO + O₂ = 2NO₂",
                phenomenon: "无色一氧化氮遇氧气瞬间氧化为红棕色二氧化氮！"
            )
        } else if id == "CO2", let lime = solutes["CaOH2"], lime.remaining > 0.002 {
            solutes["CaOH2"]?.remaining = max(0, lime.remaining - 0.03)
            solidProducts["CaCO₃", default: 0] += 0.03
            for _ in 0..<32 { spawnPrecipitate(color: .white, label: "白色碳酸钙沉淀 (CaCO₃)", fromMid: true) }
            equationBanner = EquationBannerState(
                badgeText: "反应进行中",
                badgeStyle: .reacting,
                equation: "CO₂ + Ca(OH)₂ = CaCO₃↓ + H₂O",
                phenomenon: "澄清石灰水变浑浊，生成白色碳酸钙沉淀！"
            )
        } else if id == "NO2" && waterLiquidMol > 0.1 && (solutes["HNO3"]?.remaining ?? 0) <= 0.001 {
            let rx = min(air.no2 / 3, 0.015)
            air.no2 = max(0, air.no2 - rx * 3)
            aqProducts["HNO₃", default: 0] += rx * 2
            equationBanner = EquationBannerState(
                badgeText: "反应进行中",
                badgeStyle: .reacting,
                equation: "3NO₂ + H₂O = 2HNO₃ + NO",
                phenomenon: "红棕色二氧化氮溶入水中生成硝酸与无色一氧化氮！"
            )
        }
        syncInventoryNow()
        showToast("通入 \(g.name) \(g.formula) (+\(String(format: "%.2f", g.molPerShot)) mol)")
    }

    func triggerManualShake() {
        if liquidVolume > 10 {
            disturbWave(normalizedX: 0.18, force: 175)
            disturbWave(normalizedX: 0.82, force: -175)
        }
        for i in pellets.indices {
            pellets[i].vx += CGFloat.random(in: -130...130)
            pellets[i].vy -= CGFloat.random(in: 90...200)
        }
        for i in precipitates.indices {
            precipitates[i].settled = false
            precipitates[i].vy = -CGFloat.random(in: 35...80)
            precipitates[i].vx = CGFloat.random(in: -30...30)
        }
        if soundEnabled { FeedbackService.shared.playLightImpact() }
    }

    func runClassicExperiment(_ preset: ClassicExperimentPreset) {
        presetRunTask?.cancel()
        if heaterOn { setHeater(false, side: heaterSide) }
        if matchActive { toggleMatch(false) }
        clearBeaker(silent: true)
        showToast("开始演示：\(preset.title)")

        presetRunTask = Task { @MainActor in
            var prevDelay: Double = 0
            for step in preset.steps {
                let wait = max(0, step.delaySeconds - prevDelay)
                prevDelay = step.delaySeconds
                try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
                if Task.isCancelled { return }
                showToast(step.message)
                switch step.action {
                case .addSolution(let id): addSolution(id)
                case .addSolid(let id): addMetal(id)
                case .turnOnHeater: setHeater(true, side: .left)
                case .lightMatch: toggleMatch(true)
                case .igniteFirstPellet:
                    toggleMatch(true)
                    if let first = pellets.first {
                        matchPosition = CGPoint(x: first.x, y: first.y - 10)
                    }
                }
            }
        }
    }

    func clearBeaker(silent: Bool = false) {
        if !silent { presetRunTask?.cancel() }
        liquidVolume = 0
        targetVolume = 0
        solutes.removeAll()
        waterLiquidMol = 0
        aqProducts.removeAll()
        solidProducts.removeAll()
        productNames.removeAll()
        pellets.removeAll()
        bubbles.removeAll()
        gases.removeAll()
        sparks.removeAll()
        precipitates.removeAll()
        splashes.removeAll()
        plumes.removeAll()
        pourStream = nil
        flashBurst = nil
        shockwaves.removeAll()
        fireballs.removeAll()
        screenFlashAlpha = 0
        air = AirComposition()
        temperature = 25.0
        temperatureDisplay = 25
        liquidColor = RGBAColor(r: 165, g: 215, b: 255, a: 0.24)
        targetColor = liquidColor
        waveY = Array(repeating: 0, count: waveCount)
        waveVy = Array(repeating: 0, count: waveCount)
        equationBanner = nil
        inspectCallout = nil
        syncInventoryNow()
        if !silent { showToast("烧杯已倒空并换入新鲜空气") }
    }

    // MARK: - Touch & Fluid Drag Interaction
    func handleTap(at point: CGPoint) {
        // 1. Check pellet hit
        if let hit = pellets.min(by: { hypot($0.x - point.x, $0.y - point.y) < hypot($1.x - point.x, $1.y - point.y) }),
           hypot(hit.x - point.x, hit.y - point.y) < max(26, hit.radius + 14),
           let metal = ChemistryCatalog.metals[hit.metalId] {
            let extra = hit.coating > 0.25 ? " · 表面有置换析出层" : ""
            showInspect(at: CGPoint(x: hit.x, y: hit.y - hit.radius), title: "\(metal.name) (\(metal.symbol))", subtitle: String(format: "%.3f mol · %@%@", hit.mol, formatMass(hit.mol, key: metal.symbol), extra))
            return
        }

        // 2. Check precipitate hit
        if let hitPr = precipitates.min(by: { hypot($0.x - point.x, $0.y - point.y) < hypot($1.x - point.x, $1.y - point.y) }),
           hypot(hitPr.x - point.x, hitPr.y - point.y) < 22 {
            showInspect(at: CGPoint(x: hitPr.x, y: hitPr.y - 6), title: hitPr.label, subtitle: "反应生成的固体微粒")
            return
        }

        // 3. Check liquid hit
        if liquidVolume > 10 && point.y >= liquidSurfaceY(at: point.x) - 10 {
            disturbWave(normalizedX: Double(point.x / max(1, viewportSize.width)), force: 105 / pow(currentViscosity, 0.7))
            let activeId = activeSolutionId(includeExhausted: false)
            if let id = activeId, let sol = ChemistryCatalog.solutions[id], let entry = solutes[id] {
                let sub = String(format: "约 %d mL · %.3f mol", Int(liquidVolume.rounded()), entry.remaining)
                showInspect(at: CGPoint(x: point.x, y: max(point.y, liquidSurfaceY(at: point.x) + 30)), title: "\(sol.name) (\(sol.formula))", subtitle: sub)
            } else if let lastProd = productNames.last {
                showInspect(at: CGPoint(x: point.x, y: max(point.y, liquidSurfaceY(at: point.x) + 30)), title: lastProd, subtitle: "约 \(Int(liquidVolume.rounded())) mL · 原溶质已完全反应")
            }
            return
        }

        inspectCallout = nil
    }

    /// Continuous finger drag inside liquid — responds distinctly based on solution viscosity!
    func handleFluidDrag(from prev: CGPoint, to curr: CGPoint) {
        guard liquidVolume > 12 else { return }
        let surfY = liquidSurfaceY(at: curr.x)
        let dx = curr.x - prev.x
        let dy = curr.y - prev.y
        let speed = hypot(dx, dy)
        guard curr.y >= surfY - 22 && speed > 1.5 else { return }

        let visc = currentViscosity
        let forceScale = 1.0 / pow(visc, 0.7)
        let normX = max(0.03, min(0.97, Double(curr.x / max(1, viewportSize.width))))

        disturbWave(normalizedX: normX, force: (Double(dy) * 3.8 + Double(abs(dx)) * 1.4) * forceScale)
        if dx > 2 { disturbWave(normalizedX: min(0.97, normX + 0.06), force: -Double(dx) * 2.2 * forceScale) }
        if dx < -2 { disturbWave(normalizedX: max(0.03, normX - 0.06), force: Double(dx) * 2.2 * forceScale) }

        for i in pellets.indices where pellets[i].inLiquid {
            let d = hypot(pellets[i].x - curr.x, pellets[i].y - curr.y)
            if d < 110 {
                let inf = CGFloat((1.0 - Double(d) / 110.0) * 14.0 * forceScale)
                pellets[i].vx += dx * inf
                pellets[i].vy += dy * inf * 0.85
            }
        }
        for i in precipitates.indices {
            let d = hypot(precipitates[i].x - curr.x, precipitates[i].y - curr.y)
            if d < 95 {
                precipitates[i].settled = false
                let inf = CGFloat((1.0 - Double(d) / 95.0) * 6.0 * forceScale)
                precipitates[i].vx += dx * inf
                precipitates[i].vy += dy * inf - 8
            }
        }

        if abs(curr.y - surfY) < 42 && speed > 11 && Double.random(in: 0...1) < (0.45 / visc) {
            splashes.append(SplashDroplet(
                x: curr.x + CGFloat.random(in: -5...5),
                y: surfY - 3,
                vx: dx * 6 + CGFloat.random(in: -22...22),
                vy: -CGFloat((65 + min(130, Double(speed) * 5.5)) * forceScale),
                radius: CGFloat.random(in: 1.6...4.0),
                color: liquidColor
            ))
        }

        if speed > 6 && Double.random(in: 0...1) < 0.35 {
            plumes.append(FluidPlume(
                x: curr.x,
                y: max(surfY + 8, curr.y),
                vx: dx * 3.2,
                vy: dy * 2.5,
                radius: CGFloat.random(in: 10...18),
                alpha: 0.20,
                color: RGBAColor(r: 255, g: 255, b: 255, a: 0.35)
            ))
        }
    }

    // MARK: - CoreMotion Update Hook (Tilt, Shake & Upside-Down Pour-Out)
    func applyMotion(gravityX: Double, gravityY: Double, userAx: Double, userAy: Double) {
        // Upside-down phone detection (gravityY < -0.58 => phone inverted, pour everything out!)
        if gravityY < -0.58 {
            upsideDownDuration += 1.0 / 60.0
            if liquidVolume > 0 || !pellets.isEmpty || air.h2 > 0.0005 || air.no2 > 0.0005 {
                liquidVolume = max(0, liquidVolume - 18)
                targetVolume = max(0, targetVolume - 18)
                for i in pellets.indices { pellets[i].vy -= 42 }
                if upsideDownDuration > 0.65 {
                    upsideDownDuration = 0
                    clearBeaker(silent: false)
                }
            }
            return
        } else {
            upsideDownDuration = 0
        }

        gravX = gravX * 0.72 + max(-1, min(1, gravityX)) * 0.28
        gravY = gravY * 0.72 + max(0.2, min(1.2, gravityY)) * 0.28
        targetSlope = max(-0.48, min(0.48, gravX * 0.58))

        let mag = hypot(userAx, userAy)
        if mag > 0.18 {
            let scaledX = userAx * 9.8
            let scaledY = userAy * 9.8
            shakeAx = max(-900, min(900, scaledX * 85))
            shakeAy = max(-750, min(750, scaledY * 70))

            if liquidVolume > 10 {
                let wf = max(-150, min(150, scaledX * 16))
                disturbWave(normalizedX: 0.14, force: wf)
                disturbWave(normalizedX: 0.86, force: -wf)
            }
            if mag > 0.45 {
                for i in precipitates.indices {
                    precipitates[i].settled = false
                    precipitates[i].vx += CGFloat(scaledX * 6 + Double.random(in: -12...12))
                    precipitates[i].vy -= CGFloat.random(in: 18...44)
                }
            }
        }
    }

    // MARK: - 60FPS Step
    func step(dt rawDt: Double) {
        let dt = min(rawDt, 0.04)
        ambientTime += dt
        let W = viewportSize.width
        let H = viewportSize.height
        guard W > 10, H > 10 else { return }

        // 1. Heater slide & glow
        heaterSlide += ((heaterOn ? 1.0 : 0.0) - heaterSlide) * min(1, dt * 8.5)
        heaterGlow += ((heaterOn ? 1.0 : 0.0) - heaterGlow) * min(1, dt * 3.5)

        // 2. Fluid pouring stream
        if var ps = pourStream {
            ps.phase += dt * 16
            ps.timer -= dt
            let hitY = liquidVolume > 8 ? liquidSurfaceY(at: ps.x) : H - 6
            if ps.timer > 0 {
                ps.headY = min(hitY + 8, ps.headY + CGFloat(1450 * dt))
                if ps.headY >= hitY - 4 {
                    if liquidVolume < targetVolume { liquidVolume = min(targetVolume, liquidVolume + 260 * dt) }
                    let nx = Double(ps.x / W)
                    disturbWave(normalizedX: nx, force: 55 + sin(ps.phase) * 35)
                    if Double.random(in: 0...1) < dt * 36 {
                        splashes.append(SplashDroplet(
                            x: ps.x + CGFloat.random(in: -7...7), y: hitY - 2,
                            vx: CGFloat.random(in: -115...115), vy: -CGFloat.random(in: 95...240),
                            radius: CGFloat.random(in: 1.8...4.6), color: ps.color
                        ))
                    }
                    if Double.random(in: 0...1) < dt * 20 && liquidVolume > 20 {
                        plumes.append(FluidPlume(
                            x: ps.x + CGFloat.random(in: -8...8), y: hitY + 10,
                            vx: CGFloat.random(in: -29...29), vy: CGFloat.random(in: 42...97),
                            radius: CGFloat.random(in: 10...24), alpha: 0.42, color: ps.color
                        ))
                    }
                }
                pourStream = ps
            } else {
                ps.tailY += CGFloat(1550 * dt)
                if liquidVolume < targetVolume { liquidVolume = min(targetVolume, liquidVolume + 240 * dt) }
                pourStream = ps.tailY >= hitY ? nil : ps
            }
        } else if liquidVolume < targetVolume {
            liquidVolume = min(targetVolume, liquidVolume + 220 * dt)
        }

        // Update splashes & plumes
        for i in stride(from: splashes.count - 1, through: 0, by: -1) {
            splashes[i].x += splashes[i].vx * CGFloat(dt)
            splashes[i].y += splashes[i].vy * CGFloat(dt)
            splashes[i].vy += CGFloat(680 * dt)
            let surf = liquidVolume > 8 ? liquidSurfaceY(at: splashes[i].x) : H
            if splashes[i].vy > 0 && splashes[i].y >= surf {
                disturbWave(normalizedX: Double(splashes[i].x / W), force: 16)
                splashes.remove(at: i)
            }
        }
        for i in stride(from: plumes.count - 1, through: 0, by: -1) {
            plumes[i].x += plumes[i].vx * CGFloat(dt)
            plumes[i].y += plumes[i].vy * CGFloat(dt)
            plumes[i].vx *= CGFloat(pow(0.25, dt))
            plumes[i].vy *= CGFloat(pow(0.22, dt))
            plumes[i].radius += CGFloat(24 * dt)
            plumes[i].alpha -= 0.45 * dt
            if plumes[i].alpha <= 0.01 { plumes.remove(at: i) }
        }

        liquidColor = liquidColor.interpolated(to: targetColor, progress: min(1, dt * 1.4))

        // 3. Viscosity-modulated spring waves
        let visc = currentViscosity
        let dens = currentDensity
        let k = 94.0 / pow(visc, 0.45)
        let damp = 2.8 * pow(visc, 1.15)
        let spread = 0.29 / pow(visc, 0.35)
        for i in 0..<waveCount {
            let f = -k * waveY[i] - damp * waveVy[i]
            waveVy[i] += f * dt
            waveY[i] += waveVy[i] * dt
        }
        for _ in 0..<3 {
            for i in 0..<waveCount {
                if i > 0 { waveVy[i - 1] += spread * (waveY[i] - waveY[i - 1]) * 34 * dt }
                if i < waveCount - 1 { waveVy[i + 1] += spread * (waveY[i] - waveY[i + 1]) * 34 * dt }
            }
        }

        liquidSlope += (targetSlope - liquidSlope) * min(1, dt * 7.5)
        shakeAx *= pow(0.02, dt)
        shakeAy *= pow(0.02, dt)

        let hasLiquid = liquidVolume > 12
        let activeSolId = activeSolutionId(includeExhausted: false)
        let tempFactor = min(8.0, pow(1.45, max(0, temperature - 25.0) / 10.0))

        if temperature >= 60 && !wasHeatThresholdCrossed {
            wasHeatThresholdCrossed = true
            evaluateReactions()
        } else if temperature < 55 {
            wasHeatThresholdCrossed = false
        }

        var anyReacting = false
        var soluteJustExhausted = false

        // 4. Pellets & Stoichiometric Reactions
        for i in stride(from: pellets.count - 1, through: 0, by: -1) {
            guard let metal = ChemistryCatalog.metals[pellets[i].metalId] else { continue }
            let surfY = liquidSurfaceY(at: pellets[i].x)
            let wasIn = pellets[i].inLiquid
            pellets[i].inLiquid = hasLiquid && (pellets[i].y + pellets[i].radius * 0.4 >= surfY)
            if !wasIn && pellets[i].inLiquid {
                disturbWave(normalizedX: Double(pellets[i].x / W), force: min(150, Double(abs(pellets[i].vy)) * 0.5))
            }

            let gy = max(0.25, gravY)
            if pellets[i].inLiquid {
                if metal.density < dens {
                    pellets[i].vy += (surfY + 2 - pellets[i].y) * CGFloat((54 / visc) * dt)
                    pellets[i].vx += CGFloat((gravX * 260 + shakeAx * 0.55) * dt)
                    pellets[i].vy *= CGFloat(pow(0.08, dt))
                    pellets[i].vx *= CGFloat(pow(0.45 / sqrt(visc), dt))
                } else {
                    pellets[i].vx += CGFloat((gravX * (490 / visc) + shakeAx * 0.72) * dt)
                    pellets[i].vy += CGFloat((gy * (470 / dens) + shakeAy * 0.65) * dt)
                    pellets[i].vx *= CGFloat(pow(0.24 / visc, dt))
                    pellets[i].vy *= CGFloat(pow(0.32 / visc, dt))
                }
            } else {
                pellets[i].vx += CGFloat((gravX * 1050 + shakeAx * 0.9) * dt)
                pellets[i].vy += CGFloat((gy * 1100 + shakeAy * 0.85) * dt)
            }

            let hasAquaRegia = (solutes["HCl"]?.remaining ?? 0) > 0.001 && (solutes["HNO3"]?.remaining ?? 0) > 0.001
            if pellets[i].inLiquid, let solId = activeSolId, var entry = solutes[solId], entry.remaining > 0.0004,
               let rx = ChemistryCatalog.resolveReaction(metalId: pellets[i].metalId, solutionId: solId, temperature: temperature, hasAquaRegia: hasAquaRegia),
               rx.reacts {
                let concFactor = rx.soluteRatio > 0 ? (0.28 + 0.72 * min(1.0, entry.remaining / max(0.001, entry.total))) : 1.0
                let boost = (rx.heatBoostFactor != nil && temperature > 50) ? rx.heatBoostFactor! : tempFactor
                let desiredMol = pellets[i].originalMol * rx.rate * concFactor * boost * dt * 0.36
                let maxBySol = rx.soluteRatio > 0 ? (entry.remaining / rx.soluteRatio) : Double.infinity
                let maxByWat = rx.waterRatio > 0 ? (waterLiquidMol / rx.waterRatio) : Double.infinity
                let actualMol = rx.isCatalyst
                    ? min(desiredMol, maxBySol)
                    : min(pellets[i].mol, desiredMol, maxBySol, maxByWat)

                if actualMol > 0.000001 {
                    anyReacting = true
                    if !rx.isCatalyst { pellets[i].mol -= actualMol }
                    if rx.soluteRatio > 0 {
                        let used = actualMol * rx.soluteRatio
                        entry.remaining = max(0, entry.remaining - used)
                        entry.reacted += used
                        solutes[solId] = entry
                        if solId == "H2O" { waterLiquidMol = max(0, waterLiquidMol - used) }
                    }
                    if rx.waterRatio > 0 { waterLiquidMol = max(0, waterLiquidMol - actualMol * rx.waterRatio) }
                    if rx.waterProdRatio > 0 { waterLiquidMol += actualMol * rx.waterProdRatio }
                    if rx.h2Ratio > 0 { air.h2 += actualMol * rx.h2Ratio }
                    if rx.o2Ratio > 0 { air.o2 += actualMol * rx.o2Ratio }
                    if rx.co2Ratio > 0 { air.co2 += actualMol * rx.co2Ratio }
                    if rx.no2Ratio > 0 { air.no2 += actualMol * rx.no2Ratio }
                    if let aqF = rx.productAqFormula, rx.productAqRatio > 0 { aqProducts[aqF, default: 0] += actualMol * rx.productAqRatio }
                    if let sF = rx.productSolidFormula, rx.productSolidRatio > 0 { solidProducts[sF, default: 0] += actualMol * rx.productSolidRatio }
                    if rx.deltaH < 0 { addAdiabaticHeatKJ(actualMol * (-rx.deltaH)) }
                    if let prod = rx.productSolutionName, !productNames.contains(prod) { productNames.append(prod) }

                    if let coat = rx.coatingColor {
                        pellets[i].coating = min(1, pellets[i].coating + (actualMol / pellets[i].originalMol) * 1.6)
                        pellets[i].coatingColor = coat
                        if let pCol = rx.precipitateColor, Double.random(in: 0...1) < dt * 4.2 {
                            spawnPrecipitate(color: pCol, label: rx.precipitateName ?? "置换出的金属", fromMid: false,
                                             at: CGPoint(x: pellets[i].x + CGFloat.random(in: -8...8), y: pellets[i].y))
                        }
                    }

                    pellets[i].radius = max(2.2, pellets[i].originalRadius * CGFloat(pow(max(0.01, pellets[i].mol / pellets[i].originalMol), 0.36)))

                    if let targetCol = rx.targetLiquidColor, let baseCol = ChemistryCatalog.solutions[solId]?.color {
                        let prog = min(1, entry.reacted / max(0.001, entry.total))
                        targetColor = baseCol.interpolated(to: targetCol, progress: prog)
                    }

                    if rx.dartOnSurface {
                        pellets[i].dartAngle += Double.random(in: -4.5...4.5) * dt
                        pellets[i].vx = max(-210, min(210, pellets[i].vx + CGFloat(cos(pellets[i].dartAngle) * 620 * dt)))
                    }

                    let bRate = rx.bubbleRate * (rx.heatBoostFactor != nil && temperature > 50 ? 6.5 : tempFactor)
                    if bRate > 0 && Double.random(in: 0...1) < bRate * dt * 11 {
                        bubbles.append(GasBubble(
                            x: pellets[i].x + CGFloat.random(in: -pellets[i].radius...pellets[i].radius),
                            y: pellets[i].y - pellets[i].radius * 0.4,
                            vx: CGFloat.random(in: -8...8), vy: -CGFloat.random(in: 58...136),
                            radius: CGFloat.random(in: 1.8...4.8), wobble: Double.random(in: 0...(2 * .pi))
                        ))
                    }
                    if let gCol = rx.gasColor, Double.random(in: 0...1) < dt * 11 {
                        gases.append(GasCloud(x: pellets[i].x + CGFloat.random(in: -22...22), y: surfY - 4,
                                              vx: CGFloat.random(in: -13...13), vy: -CGFloat.random(in: 28...60),
                                              radius: CGFloat.random(in: 18...38), alpha: 0.72, color: gCol))
                    }
                    if rx.producesSteam && Double.random(in: 0...1) < dt * 8 {
                        gases.append(GasCloud(x: pellets[i].x + CGFloat.random(in: -9...9), y: surfY - 6,
                                              vx: CGFloat.random(in: -13...13), vy: -CGFloat.random(in: 38...70),
                                              radius: CGFloat.random(in: 12...26), alpha: 0.48, color: .white.opacity(0.7)))
                    }
                    if rx.producesSparks && Double.random(in: 0...1) < dt * 7 {
                        sparks.append(SparkParticle(x: pellets[i].x, y: pellets[i].y - 3,
                                                    px: pellets[i].x, py: pellets[i].y - 3,
                                                    vx: CGFloat.random(in: -75...75), vy: -CGFloat.random(in: 80...190),
                                                    life: Double.random(in: 0.28...0.50), color: rx.sparkColor))
                    }
                    if let pCol = rx.precipitateColor, rx.coatingColor == nil, Double.random(in: 0...1) < dt * 11 {
                        spawnPrecipitate(color: pCol, label: rx.precipitateName ?? "反应沉淀物", fromMid: true)
                    }

                    if rx.soluteRatio > 0 && entry.remaining <= 0.0004 {
                        solutes[solId]?.remaining = 0
                        soluteJustExhausted = true
                    }
                    if pellets[i].mol <= 0.0004 {
                        pellets.remove(at: i)
                        if pellets.isEmpty, var banner = equationBanner, banner.badgeStyle == .reacting {
                            banner.badgeStyle = .done
                            banner.badgeText = "固体已完全反应消失"
                            equationBanner = banner
                        }
                        continue
                    }
                }
            }

            pellets[i].x += pellets[i].vx * CGFloat(dt)
            pellets[i].y += pellets[i].vy * CGFloat(dt)
            let floorY = beakerBottomY - pellets[i].radius - 3
            if pellets[i].x < pellets[i].radius + 4 { pellets[i].x = pellets[i].radius + 4; pellets[i].vx = abs(pellets[i].vx) * 0.55 }
            if pellets[i].x > W - pellets[i].radius - 4 { pellets[i].x = W - pellets[i].radius - 4; pellets[i].vx = -abs(pellets[i].vx) * 0.55 }
            if pellets[i].y > floorY {
                pellets[i].y = floorY
                pellets[i].vy = -pellets[i].vy * 0.24
                pellets[i].vx *= 0.74
            }
        }

        if soluteJustExhausted && !pellets.isEmpty, var banner = equationBanner {
            banner.badgeStyle = .exhausted
            banner.badgeText = "溶液已耗尽 · 固体过量"
            equationBanner = banner
        }

        // Pellet collisions
        for i in 0..<pellets.count {
            for j in (i + 1)..<pellets.count {
                let dx = pellets[j].x - pellets[i].x
                let dy = pellets[j].y - pellets[i].y
                let dist = max(0.01, hypot(dx, dy))
                let minD = pellets[i].radius + pellets[j].radius + 0.6
                if dist < minD {
                    let ov = (minD - dist) * 0.5
                    let nx = dx / dist, ny = dy / dist
                    pellets[i].x -= nx * ov; pellets[i].y -= ny * ov
                    pellets[j].x += nx * ov; pellets[j].y += ny * ov
                }
            }
        }

        // 4.5 Dry Solid + Gas Heating Reactions (Na/K/Mg/Fe/P/S/C + O2/CO2)
        if !pellets.isEmpty && temperature >= 75 {
            for i in stride(from: pellets.count - 1, through: 0, by: -1) {
                guard !pellets[i].inLiquid else { continue }
                let mId = pellets[i].metalId
                if (mId == "Na" || mId == "K" || mId == "Li") && air.o2 > 0.0004 && temperature >= 125 {
                    let act = min(pellets[i].mol, pellets[i].originalMol * 0.65 * dt)
                    pellets[i].mol -= act
                    air.o2 = max(0, air.o2 - act * 0.5)
                    solidProducts["Na₂O₂", default: 0] += act * 0.5
                    addAdiabaticHeatKJ(act * 255)
                    equationBanner = EquationBannerState(badgeText: "燃烧反应", badgeStyle: .fire, equation: "2Na + O₂ =(△) Na₂O₂", phenomenon: "钠受热在氧气中剧烈燃烧，发出明亮黄色火焰！")
                    if pellets[i].mol <= 0.0004 { pellets.remove(at: i) }
                } else if mId == "Mg" && air.co2 > 0.0004 && temperature >= 140 {
                    let act = min(pellets[i].mol, pellets[i].originalMol * 0.55 * dt)
                    pellets[i].mol -= act
                    air.co2 = max(0, air.co2 - act * 0.5)
                    solidProducts["MgO", default: 0] += act
                    addAdiabaticHeatKJ(act * 405)
                    equationBanner = EquationBannerState(badgeText: "燃烧反应", badgeStyle: .fire, equation: "2Mg + CO₂ =(点燃) 2MgO + C", phenomenon: "镁在二氧化碳中依然剧烈燃烧，生成白色氧化镁与黑色碳粒！")
                    if pellets[i].mol <= 0.0004 { pellets.remove(at: i) }
                } else if mId == "Fe" && air.o2 > 0.0004 && temperature >= 165 {
                    let act = min(pellets[i].mol, pellets[i].originalMol * 0.50 * dt)
                    pellets[i].mol -= act
                    air.o2 = max(0, air.o2 - act * 0.67)
                    solidProducts["Fe₃O₄", default: 0] += act * 0.33
                    addAdiabaticHeatKJ(act * 373)
                    equationBanner = EquationBannerState(badgeText: "燃烧反应", badgeStyle: .fire, equation: "3Fe + 2O₂ =(点燃) Fe₃O₄", phenomenon: "铁在氧气中剧烈燃烧、火星四射，生成黑色四氧化三铁！")
                    if pellets[i].mol <= 0.0004 { pellets.remove(at: i) }
                }
            }
        }

        // 5. System Temperature: Gradual Heater Warm-up + Reactions + Optional Realistic Cooling
        if heaterOn {
            let glowPower = heaterGlow * heaterGlow
            let capNow = 0.10 + (liquidVolume / 1000.0) * 4.184
            let targetDegPerSec = hasLiquid ? 11.0 : 15.5
            addAdiabaticHeatKJ(capNow * targetDegPerSec * glowPower * dt)
            let autoIgniteTemp = hasLiquid ? 92.0 : 145.0
            if explosionCooldown <= 0 && heaterGlow > 0.72 && air.isH2Explosive && temperature >= autoIgniteTemp {
                explosionCooldown = 0.65
                let reactedO2 = min(air.o2, air.h2 * 0.5)
                let reactedH2 = reactedO2 * 2.0
                air.h2 = max(0, air.h2 - reactedH2)
                air.o2 = max(0, air.o2 - reactedO2)
                air.h2o += reactedH2
                addAdiabaticHeatKJ(reactedH2 * 241.8)
                screenFlashAlpha = 0.75
                if soundEnabled { FeedbackService.shared.playExplosionHaptic() }
                syncInventoryNow()
                equationBanner = EquationBannerState(
                    badgeText: "通红加热丝引爆！", badgeStyle: .fire,
                    equation: "2H₂ + O₂ =(△) 2H₂O",
                    phenomenon: "通红加热丝加热易燃混合气体至燃点，发生剧烈爆鸣！"
                )
            }
        } else if !isAdiabatic {
            let kCool = hasLiquid ? 0.042 : 0.085
            temperature += (25.0 - temperature) * (1.0 - exp(-kCool * dt))
        }
        let roundedTemp = Int(temperature.rounded())
        if roundedTemp != temperatureDisplay { temperatureDisplay = roundedTemp }
        if explosionCooldown > 0 { explosionCooldown = max(0, explosionCooldown - dt) }

        if hasLiquid && temperature >= 88 {
            let boil = min(1, (temperature - 86) / 14)
            if Double.random(in: 0...1) < boil * dt * 26 {
                bubbles.append(GasBubble(x: CGFloat.random(in: 24...(W - 24)), y: beakerBottomY - 6,
                                         vx: CGFloat.random(in: -12...12), vy: -CGFloat.random(in: 85...180),
                                         radius: CGFloat.random(in: 2.2...6.0), wobble: Double.random(in: 0...(2 * .pi))))
            }
            if Double.random(in: 0...1) < boil * dt * 12 {
                let sx = CGFloat.random(in: 24...(W - 24))
                gases.append(GasCloud(x: sx, y: liquidSurfaceY(at: sx) - 4,
                                      vx: CGFloat.random(in: -12...12), vy: -CGFloat.random(in: 32...58),
                                      radius: CGFloat.random(in: 14...32), alpha: 0.36 * boil, color: .white.opacity(0.72)))
            }
        }

        airSyncAccum += dt
        if airSyncAccum >= 0.16 {
            airSyncAccum = 0
            syncInventoryNow()
        }

        // Update screen flash, explosion shockwaves & turbulent fireballs
        if screenFlashAlpha > 0 { screenFlashAlpha = max(0, screenFlashAlpha - 4.8 * dt) }
        for i in stride(from: shockwaves.count - 1, through: 0, by: -1) {
            shockwaves[i].radius += shockwaves[i].speed * CGFloat(dt)
            shockwaves[i].alpha -= shockwaves[i].decay * dt
            if shockwaves[i].alpha <= 0.01 { shockwaves.remove(at: i) }
        }
        for i in stride(from: fireballs.count - 1, through: 0, by: -1) {
            fireballs[i].age += dt
            fireballs[i].x += fireballs[i].vx * CGFloat(dt)
            fireballs[i].y += fireballs[i].vy * CGFloat(dt)
            fireballs[i].vx *= CGFloat(pow(0.14, dt))
            fireballs[i].vy = fireballs[i].vy * CGFloat(pow(0.16, dt)) - CGFloat(36 * dt)
            fireballs[i].radius += fireballs[i].grow * CGFloat(dt)
            fireballs[i].grow *= CGFloat(pow(0.25, dt))
            if fireballs[i].age >= fireballs[i].maxAge { fireballs.remove(at: i) }
        }

        // 6. Matchstick ignition (Living Flame + Photorealistic Hydrogen Explosion!)
        if matchActive {
            matchFlicker += dt * 22
            matchStrikeAge += dt
            matchLife -= dt
            let targetBend = max(-18.0, min(18.0, -Double(matchVelocity.dx) * 0.45))
            matchFlameBend += (targetBend - matchFlameBend) * min(1, dt * 12)
            matchVelocity.dx *= CGFloat(pow(0.04, dt))
            matchVelocity.dy *= CGFloat(pow(0.04, dt))

            if Double.random(in: 0...1) < dt * 7 {
                gases.append(GasCloud(
                    x: matchPosition.x + CGFloat(matchFlameBend * 0.7 + Double.random(in: -2...2)),
                    y: matchPosition.y - 34,
                    vx: CGFloat.random(in: -6...6), vy: -CGFloat.random(in: 24...42),
                    radius: CGFloat.random(in: 5...11), alpha: 0.22, color: .gray.opacity(0.6)
                ))
            }

            // Matchstick stays lit until turned off manually or dipped in liquid (NEVER times out or extinguishes on explosion!)
            if false {
                toggleMatch(false)
            } else {
                let fx = matchPosition.x, fy = matchPosition.y
                let surfY = hasLiquid ? liquidSurfaceY(at: fx) : H + 40
                if hasLiquid && fy > surfY + 6 {
                    toggleMatch(false)
                    showToast("火柴浸入液体熄灭")
                } else {
                    if explosionCooldown <= 0 && air.isH2Explosive && fy > 95 && fy < surfY {
                        explosionCooldown = 0.5
                        let reactedO2 = min(air.o2, air.h2 * 0.5)
                        let reactedH2 = reactedO2 * 2.0
                        let blast = min(1.7, 0.8 + reactedH2 / 0.06)
                        air.h2 = max(0, air.h2 - reactedH2)
                        air.o2 = max(0, air.o2 - reactedO2)
                        air.h2o += reactedH2
                        addAdiabaticHeatKJ(reactedH2 * 241.8)
                        syncInventoryNow()

                        if soundEnabled { FeedbackService.shared.playExplosionHaptic() }
                        explosionShakeTrigger += 1
                        screenFlashAlpha = 0.88
                        flashBurst = FlashBurst(x: fx, y: fy, radius: 85, alpha: 1.0, color: Color(red: 0.88, green: 0.95, blue: 1.0))
                        for f in 0..<22 {
                            let ang = (Double(f) / 22.0) * 2 * .pi + Double.random(in: -0.18...0.18)
                            let dist = Double.random(in: 0...24)
                            let spd = Double.random(in: 80...(320 * blast))
                            fireballs.append(FireballPuff(
                                x: fx + CGFloat(cos(ang) * dist), y: fy + CGFloat(sin(ang) * dist),
                                vx: CGFloat(cos(ang) * spd), vy: CGFloat(sin(ang) * spd - 20),
                                radius: CGFloat.random(in: 18...42), grow: CGFloat.random(in: 140...280),
                                maxAge: Double.random(in: 0.65...1.20)
                            ))
                        }
                        shockwaves.append(contentsOf: [
                            ShockwaveRing(x: fx, y: fy, radius: 18, speed: 820, alpha: 0.98, decay: 2.3, lineWidth: 9, color: .white),
                            ShockwaveRing(x: fx, y: fy, radius: 10, speed: 620, alpha: 0.92, decay: 1.9, lineWidth: 14, color: .cyan),
                            ShockwaveRing(x: fx, y: fy, radius: 6, speed: 440, alpha: 0.75, decay: 1.5, lineWidth: 7, color: .orange)
                        ])

                        if hasLiquid {
                            for w in 0..<waveCount {
                                let dist = abs((CGFloat(w) / CGFloat(waveCount - 1)) * W - fx) / W
                                waveVy[w] += (320 * blast) * (1.0 - Double(dist) * 0.55) * (w % 2 == 0 ? 1.0 : -0.78)
                            }
                            for _ in 0..<30 {
                                splashes.append(SplashDroplet(
                                    x: fx + CGFloat.random(in: -W * 0.35...W * 0.35), y: surfY - 4,
                                    vx: CGFloat.random(in: -170...170), vy: -CGFloat.random(in: 180...460),
                                    radius: CGFloat.random(in: 2.2...5.4), color: liquidColor
                                ))
                            }
                        }
                        for i in pellets.indices {
                            pellets[i].vx += CGFloat.random(in: -190...190)
                            pellets[i].vy -= CGFloat.random(in: 150...350)
                        }
                        for k in 0..<64 {
                            let ang = Double.random(in: 0...(2 * .pi))
                            let spd = Double.random(in: 150...580)
                            sparks.append(SparkParticle(
                                x: fx, y: fy, px: fx, py: fy,
                                vx: CGFloat(cos(ang) * spd), vy: CGFloat(sin(ang) * spd),
                                life: Double.random(in: 0.38...0.86),
                                color: k % 4 == 0 ? .white : (k % 4 == 1 ? .cyan : (k % 4 == 2 ? .yellow : .orange))
                            ))
                        }
                        for _ in 0..<18 {
                            gases.append(GasCloud(
                                x: fx + CGFloat.random(in: -W * 0.32...W * 0.32),
                                y: fy + CGFloat.random(in: -60...60),
                                vx: CGFloat.random(in: -30...30), vy: -CGFloat.random(in: 16...54),
                                radius: CGFloat.random(in: 30...62), alpha: 0.46, color: Color.cyan.opacity(0.45)
                            ))
                        }

                        // Keep matchstick lit (do NOT extinguish on explosion!)
                        equationBanner = EquationBannerState(
                            badgeText: "剧烈爆炸", badgeStyle: .fire,
                            equation: "2H₂ + O₂ =(点燃) 2H₂O",
                            phenomenon: String(format: "剧烈爆炸！消耗 %.3f mol H₂ 与 %.3f mol O₂，放热 %.1f kJ", reactedH2, reactedO2, reactedH2 * 241.8)
                        )
                    }
                    for i in stride(from: pellets.count - 1, through: 0, by: -1) where !pellets[i].inLiquid {
                        if hypot(pellets[i].x - fx, pellets[i].y - fy) < 38 {
                            if pellets[i].metalId == "Mg" {
                                flashBurst = FlashBurst(x: pellets[i].x, y: pellets[i].y, radius: 55, alpha: 1.0, color: .white)
                                pellets.remove(at: i)
                                equationBanner = EquationBannerState(badgeText: "燃烧反应", badgeStyle: .fire, equation: "2Mg + O₂ =(点燃) 2MgO", phenomenon: "镁在空气中剧烈燃烧，发出耀眼白光！")
                            } else if pellets[i].metalId == "Na" {
                                flashBurst = FlashBurst(x: pellets[i].x, y: pellets[i].y, radius: 45, alpha: 0.95, color: .yellow)
                                pellets.remove(at: i)
                                equationBanner = EquationBannerState(badgeText: "燃烧反应", badgeStyle: .fire, equation: "2Na + O₂ =(点燃) Na₂O₂", phenomenon: "金属钠在空气中剧烈燃烧，发出明亮的黄色火焰！")
                            }
                        }
                    }
                }
            }
        }

        if var fl = flashBurst {
            fl.radius += CGFloat(420 * dt)
            fl.alpha -= 2.4 * dt
            flashBurst = fl.alpha <= 0.01 ? nil : fl
        }

        // Update bubbles, gases, sparks, precipitates
        for i in stride(from: bubbles.count - 1, through: 0, by: -1) {
            bubbles[i].wobble += dt * 7
            bubbles[i].x += CGFloat((Double(bubbles[i].vx) + sin(bubbles[i].wobble) * 16 + shakeAx * 0.08) * dt)
            bubbles[i].y += bubbles[i].vy * CGFloat(dt)
            if bubbles[i].y <= liquidSurfaceY(at: bubbles[i].x) + 2 || !hasLiquid { bubbles.remove(at: i) }
        }
        let gasFloorY: CGFloat = hasLiquid ? (liquidTopY - 10) : (beakerBottomY - 16)
        let gasCeilY: CGFloat = 96
        for i in stride(from: gases.count - 1, through: 0, by: -1) {
            if gases[i].ay != 0 {
                gases[i].vy = max(-95, min(105, gases[i].vy + gases[i].ay * CGFloat(dt)))
            }
            gases[i].vx += CGFloat.random(in: -55...55) * CGFloat(dt)
            gases[i].x += gases[i].vx * CGFloat(dt)
            gases[i].y += gases[i].vy * CGFloat(dt)
            if gases[i].x < 16 { gases[i].x = 16; gases[i].vx = abs(gases[i].vx) * 0.65 }
            if gases[i].x > W - 16 { gases[i].x = W - 16; gases[i].vx = -abs(gases[i].vx) * 0.65 }
            if gases[i].y < gasCeilY && gases[i].ay < 0 {
                gases[i].y = gasCeilY
                gases[i].vy *= -0.15
            }
            if gases[i].y > gasFloorY && gases[i].ay > 0 {
                gases[i].y = gasFloorY
                gases[i].vy *= -0.15
            }
            gases[i].radius += CGFloat(24 * dt)
            gases[i].alpha -= 0.11 * dt
            if gases[i].alpha <= 0.02 || gases[i].y < -60 { gases.remove(at: i) }
        }
        for i in stride(from: sparks.count - 1, through: 0, by: -1) {
            sparks[i].px = sparks[i].x
            sparks[i].py = sparks[i].y
            sparks[i].x += sparks[i].vx * CGFloat(dt)
            sparks[i].y += sparks[i].vy * CGFloat(dt)
            sparks[i].vy += CGFloat(320 * dt)
            if sparks[i].x < 4 || sparks[i].x > W - 4 { sparks[i].vx *= -0.6 }
            sparks[i].life -= dt
            if sparks[i].life <= 0 { sparks.remove(at: i) }
        }
        let floorP = beakerBottomY - 3
        for i in precipitates.indices {
            if precipitates[i].y > floorP - precipitates[i].radius {
                precipitates[i].y = floorP - precipitates[i].radius
            }
            if precipitates[i].settled { continue }
            precipitates[i].vx += CGFloat((gravX * 42 + shakeAx * 0.16) * dt)
            precipitates[i].x += precipitates[i].vx * CGFloat(dt)
            precipitates[i].y += precipitates[i].vy * CGFloat(dt)
            precipitates[i].vy = min(38, precipitates[i].vy + CGFloat((24 * max(0.3, gravY) + shakeAy * 0.12) * dt))
            precipitates[i].vx *= 0.96
            precipitates[i].x = max(8, min(W - 8, precipitates[i].x))
            if precipitates[i].y >= floorP - precipitates[i].radius {
                precipitates[i].y = floorP - precipitates[i].radius - CGFloat.random(in: 0...2)
                precipitates[i].settled = true
            }
        }
    }

    // MARK: - Helpers
    private func evaluateReactions(priorityMetalId: String? = nil) {
        guard activeSolutionId(includeExhausted: true) != nil, !pellets.isEmpty else { return }
        guard let solId = activeSolutionId(includeExhausted: false) else {
            if var b = equationBanner {
                b.badgeStyle = .exhausted
                b.badgeText = "溶液已耗尽 · 固体过量"
                equationBanner = b
            }
            return
        }

        let present = Array(Set(pellets.map(\.metalId)))
        let ordered = priorityMetalId.map { p in [p] + present.filter { $0 != p } } ?? present

        let hasAquaRegia = (solutes["HCl"]?.remaining ?? 0) > 0.001 && (solutes["HNO3"]?.remaining ?? 0) > 0.001
        for mId in ordered {
            if let rx = ChemistryCatalog.resolveReaction(metalId: mId, solutionId: solId, temperature: temperature, hasAquaRegia: hasAquaRegia), rx.reacts {
                equationBanner = EquationBannerState(badgeText: "反应进行中", badgeStyle: .reacting, equation: rx.equation, phenomenon: rx.phenomenon)
                return
            }
        }
        if let first = ordered.first, let rx = ChemistryCatalog.resolveReaction(metalId: first, solutionId: solId, temperature: temperature, hasAquaRegia: hasAquaRegia) {
            equationBanner = EquationBannerState(
                badgeText: rx.isPassivated ? "钝化现象" : "无明显反应",
                badgeStyle: rx.isPassivated ? .passivated : .none,
                equation: rx.equation,
                phenomenon: rx.phenomenon
            )
        }
    }

    private func spawnPrecipitate(color: Color, label: String, fromMid: Bool, at point: CGPoint? = nil) {
        guard liquidVolume >= 15 else { return }
        let x = point?.x ?? CGFloat.random(in: 12...(viewportSize.width - 12))
        let y = point?.y ?? (fromMid
            ? CGFloat.random(in: (liquidTopY + 14)...max(liquidTopY + 24, viewportSize.height - 28))
            : viewportSize.height - CGFloat.random(in: 16...36))
        precipitates.append(PrecipitateGrain(x: x, y: y, vx: CGFloat.random(in: -9...9), vy: CGFloat.random(in: 10...26), radius: CGFloat.random(in: 2.3...4.8), color: color, label: label))
        if precipitates.count > 200 { precipitates.removeFirst() }
    }

    private func showInspect(at pt: CGPoint, title: String, subtitle: String) {
        inspectCallout = InspectCallout(x: pt.x, y: pt.y, title: title, subtitle: subtitle)
        inspectDismissTask?.cancel()
        inspectDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            if !Task.isCancelled { inspectCallout = nil }
        }
    }

    func showToast(_ msg: String) {
        toastMessage = msg
        toastDismissTask?.cancel()
        toastDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if !Task.isCancelled { toastMessage = nil }
        }
    }
}
