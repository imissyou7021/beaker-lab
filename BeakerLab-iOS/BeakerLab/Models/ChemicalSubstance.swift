import SwiftUI

// MARK: - RGBA Color Helper for Smooth Chemical Color Interpolation
struct RGBAColor: Equatable {
    var r: Double // 0...255
    var g: Double // 0...255
    var b: Double // 0...255
    var a: Double // 0...1

    var swiftUIColor: Color {
        Color(red: r / 255.0, green: g / 255.0, blue: b / 255.0, opacity: a)
    }

    func interpolated(to target: RGBAColor, progress: Double) -> RGBAColor {
        let t = max(0, min(1, progress))
        return RGBAColor(
            r: r + (target.r - r) * t,
            g: g + (target.g - g) * t,
            b: b + (target.b - b) * t,
            a: a + (target.a - a) * t
        )
    }
}

// MARK: - Solution Appearance & Fluid Properties
enum BottleAppearance {
    case clearGlass
    case brownLightProof      // AgNO3, conc. HNO3
    case rubberStopperAlkali  // NaOH
}

struct SolutionSubstance: Identifiable, Hashable {
    let id: String
    let formula: String          // Display with Unicode subscripts e.g. "CuSO₄"
    let sortKey: String          // A-Z sorting key
    let name: String
    let shortName: String
    let appearanceTrait: String  // e.g. "棕色避光瓶", "蓝色透明"
    let color: RGBAColor
    let bottleStyle: BottleAppearance
    let hasFumes: Bool
    let fumeColor: Color
    let priority: Int
    let molPerPour: Double       // Real solute moles per 140mL pour
    let waterMolPerPour: Double  // Solvent H2O(l) moles per 140mL pour
    let viscosity: Double        // 1.0 = water, >1.0 = more viscous (e.g. H2SO4 = 1.38)
    let density: Double          // g/cm³

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: SolutionSubstance, rhs: SolutionSubstance) -> Bool { lhs.id == rhs.id }
}

enum SolidCategory {
    case metal
    case compoundSolid
}

// MARK: - Metal & Solid Pellet Substance
struct MetalSubstance: Identifiable, Hashable {
    let id: String
    let symbol: String           // Display formula ("Al", "CaCO₃", etc.)
    let sortKey: String          // A-Z sorting key
    let name: String
    let category: SolidCategory
    let appearanceTrait: String
    let density: Double          // g/cm³ (< liquid density floats!)
    let highlight: Color
    let baseColor: Color
    let shadowColor: Color
    let hasWaxySheen: Bool       // Sodium/Potassium soft cut sheen
    let dropCount: Int
    let molPerPellet: Double     // Real moles per pellet (e.g. 0.025 mol)
    let pelletRadius: CGFloat

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: MetalSubstance, rhs: MetalSubstance) -> Bool { lhs.id == rhs.id }
}

// MARK: - Guided Classic Textbook Experiment Preset
enum ExperimentAction {
    case addSolution(String)
    case addSolid(String)
    case turnOnHeater
    case lightMatch
    case igniteFirstPellet
}

struct ExperimentStep {
    let delaySeconds: Double
    let message: String
    let action: ExperimentAction
}

struct ClassicExperimentPreset: Identifiable {
    let id: String
    let icon: String
    let title: String
    let tag: String
    let subtitle: String
    let steps: [ExperimentStep]
}

// MARK: - Stoichiometric & Thermochemical Reaction Rule (per 1.0 mol metal reacted)
struct ReactionRule {
    let reacts: Bool
    let isCatalyst: Bool
    let equation: String
    let phenomenon: String
    let isPassivated: Bool
    let productSolutionName: String?
    let precipitateName: String?
    let rate: Double
    let soluteRatio: Double          // mol solute consumed per 1 mol solid
    let waterRatio: Double           // mol H2O(l) consumed per 1 mol solid
    let waterProdRatio: Double       // mol H2O(l) produced per 1 mol solid
    let h2Ratio: Double              // mol H2(g) produced
    let o2Ratio: Double              // mol O2(g) produced
    let co2Ratio: Double             // mol CO2(g) produced
    let no2Ratio: Double             // mol NO2(g) produced
    let productAqFormula: String?    // e.g. "ZnCl₂"
    let productAqRatio: Double       // mol aq product per 1 mol solid
    let productSolidFormula: String? // e.g. "Cu", "Ag", "Cu(OH)₂"
    let productSolidRatio: Double    // mol solid product per 1 mol solid
    let deltaH: Double               // kJ per 1 mol solid (negative = exothermic!)
    let bubbleRate: Double
    let dartOnSurface: Bool
    let producesSteam: Bool
    let producesSparks: Bool
    let sparkColor: Color
    let gasColor: Color?
    let coatingColor: Color?
    let precipitateColor: Color?
    let targetLiquidColor: RGBAColor?
    let heatBoostFactor: Double?
    let heatActivationTemp: Double?
    let heatedOverride: Box<ReactionRule>?

    init(
        reacts: Bool,
        isCatalyst: Bool = false,
        equation: String,
        phenomenon: String,
        isPassivated: Bool = false,
        productSolutionName: String? = nil,
        precipitateName: String? = nil,
        rate: Double = 0,
        soluteRatio: Double = 1.0,
        waterRatio: Double = 0,
        waterProdRatio: Double = 0,
        h2Ratio: Double = 0,
        o2Ratio: Double = 0,
        co2Ratio: Double = 0,
        no2Ratio: Double = 0,
        productAqFormula: String? = nil,
        productAqRatio: Double = 0,
        productSolidFormula: String? = nil,
        productSolidRatio: Double = 0,
        deltaH: Double = 0,
        bubbleRate: Double = 0,
        dartOnSurface: Bool = false,
        producesSteam: Bool = false,
        producesSparks: Bool = false,
        sparkColor: Color = .orange,
        gasColor: Color? = nil,
        coatingColor: Color? = nil,
        precipitateColor: Color? = nil,
        targetLiquidColor: RGBAColor? = nil,
        heatBoostFactor: Double? = nil,
        heatActivationTemp: Double? = nil,
        heatedOverride: ReactionRule? = nil
    ) {
        self.reacts = reacts
        self.isCatalyst = isCatalyst
        self.equation = equation
        self.phenomenon = phenomenon
        self.isPassivated = isPassivated
        self.productSolutionName = productSolutionName
        self.precipitateName = precipitateName
        self.rate = rate
        self.soluteRatio = soluteRatio
        self.waterRatio = waterRatio
        self.waterProdRatio = waterProdRatio
        self.h2Ratio = h2Ratio
        self.o2Ratio = o2Ratio
        self.co2Ratio = co2Ratio
        self.no2Ratio = no2Ratio
        self.productAqFormula = productAqFormula
        self.productAqRatio = productAqRatio
        self.productSolidFormula = productSolidFormula
        self.productSolidRatio = productSolidRatio
        self.deltaH = deltaH
        self.bubbleRate = bubbleRate
        self.dartOnSurface = dartOnSurface
        self.producesSteam = producesSteam
        self.producesSparks = producesSparks
        self.sparkColor = sparkColor
        self.gasColor = gasColor
        self.coatingColor = coatingColor
        self.precipitateColor = precipitateColor
        self.targetLiquidColor = targetLiquidColor
        self.heatBoostFactor = heatBoostFactor
        self.heatActivationTemp = heatActivationTemp
        self.heatedOverride = heatedOverride.map(Box.init)
    }
}

final class Box<T> {
    let value: T
    init(_ value: T) { self.value = value }
}

// MARK: - Gas Substance (Direct Injection into Sealed Beaker)
struct GasSubstance: Identifiable, Hashable {
    let id: String
    let formula: String
    let name: String
    let trait: String
    let color: Color
    let cloudColor: Color
    let molPerShot: Double

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (lhs: GasSubstance, rhs: GasSubstance) -> Bool { lhs.id == rhs.id }
}

// MARK: - Periodic Table Element Tile
enum ElementActionKind {
    case metal
    case solution
    case gas
}

struct PeriodicElementItem: Identifiable {
    let z: Int
    let symbol: String
    let name: String
    let period: Int
    let group: Int
    let familyColor: Color
    let stateLabel: String // "固" / "液" / "气"
    let action: ElementActionKind
    let refId: String

    var id: Int { z }
}
