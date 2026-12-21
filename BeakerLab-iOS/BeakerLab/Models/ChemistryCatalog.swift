import SwiftUI

/// Central China Junior & Senior High School Chemistry Catalog (31 substances, sorted A -> Z).
/// Includes real molar stoichiometry and standard reaction enthalpies ΔH (kJ/mol).
enum ChemistryCatalog {

    // MARK: - 15 Common Solutions (Sorted A -> Z)
    static let solutions: [String: SolutionSubstance] = [
        "AgNO3": SolutionSubstance(id: "AgNO3", formula: "AgNO₃", sortKey: "AgNO3", name: "硝酸银溶液", shortName: "硝酸银", appearanceTrait: "棕色避光瓶", color: RGBAColor(r: 195, g: 220, b: 245, a: 0.24), bottleStyle: .brownLightProof, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.21, waterMolPerPour: 7.60, viscosity: 1.08, density: 1.08),
        "BaCl2": SolutionSubstance(id: "BaCl2", formula: "BaCl₂", sortKey: "BaCl2", name: "氯化钡溶液", shortName: "氯化钡", appearanceTrait: "无色透明", color: RGBAColor(r: 200, g: 222, b: 246, a: 0.25), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.21, waterMolPerPour: 7.60, viscosity: 1.06, density: 1.09),
        "CaOH2": SolutionSubstance(id: "CaOH2", formula: "Ca(OH)₂", sortKey: "Ca(OH)2", name: "澄清石灰水", shortName: "石灰水", appearanceTrait: "胶塞·微碱", color: RGBAColor(r: 210, g: 226, b: 244, a: 0.26), bottleStyle: .rubberStopperAlkali, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.08, waterMolPerPour: 7.70, viscosity: 1.04, density: 1.02),
        "CuSO4": SolutionSubstance(id: "CuSO4", formula: "CuSO₄", sortKey: "CuSO4", name: "硫酸铜溶液", shortName: "硫酸铜", appearanceTrait: "蓝色透明", color: RGBAColor(r: 32, g: 160, b: 255, a: 0.56), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.14, waterMolPerPour: 7.60, viscosity: 1.12, density: 1.12),
        "FeCl3": SolutionSubstance(id: "FeCl3", formula: "FeCl₃", sortKey: "FeCl3", name: "氯化铁溶液", shortName: "氯化铁", appearanceTrait: "棕黄透明", color: RGBAColor(r: 218, g: 148, b: 28, a: 0.58), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.21, waterMolPerPour: 7.55, viscosity: 1.15, density: 1.16),
        "H2O": SolutionSubstance(id: "H2O", formula: "H₂O", sortKey: "H2O", name: "蒸馏水", shortName: "蒸馏水", appearanceTrait: "无色澄澈", color: RGBAColor(r: 165, g: 215, b: 255, a: 0.24), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 1, molPerPour: 7.78, waterMolPerPour: 7.78, viscosity: 1.00, density: 1.00),
        "H2O2": SolutionSubstance(id: "H2O2", formula: "H₂O₂", sortKey: "H2O2", name: "过氧化氢溶液", shortName: "双氧水", appearanceTrait: "棕色避光瓶", color: RGBAColor(r: 188, g: 226, b: 252, a: 0.26), bottleStyle: .brownLightProof, hasFumes: false, fumeColor: .clear, priority: 4, molPerPour: 0.40, waterMolPerPour: 7.30, viscosity: 1.06, density: 1.05),
        "H2SO4": SolutionSubstance(id: "H2SO4", formula: "H₂SO₄", sortKey: "H2SO4", name: "稀硫酸", shortName: "稀硫酸", appearanceTrait: "无色略稠", color: RGBAColor(r: 200, g: 224, b: 248, a: 0.26), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 4, molPerPour: 0.21, waterMolPerPour: 7.50, viscosity: 1.38, density: 1.24),
        "HCl": SolutionSubstance(id: "HCl", formula: "HCl", sortKey: "HCl", name: "稀盐酸", shortName: "稀盐酸", appearanceTrait: "无色微雾", color: RGBAColor(r: 190, g: 224, b: 252, a: 0.25), bottleStyle: .clearGlass, hasFumes: true, fumeColor: .white.opacity(0.72), priority: 4, molPerPour: 0.28, waterMolPerPour: 7.50, viscosity: 1.02, density: 1.04),
        "HNO3": SolutionSubstance(id: "HNO3", formula: "HNO₃(浓)", sortKey: "HNO3", name: "浓硝酸", shortName: "浓硝酸", appearanceTrait: "棕色瓶·淡黄", color: RGBAColor(r: 250, g: 224, b: 120, a: 0.40), bottleStyle: .brownLightProof, hasFumes: true, fumeColor: .orange.opacity(0.75), priority: 6, molPerPour: 1.96, waterMolPerPour: 4.00, viscosity: 1.18, density: 1.35),
        "KMnO4": SolutionSubstance(id: "KMnO4", formula: "KMnO₄", sortKey: "KMnO4", name: "高锰酸钾溶液", shortName: "高锰酸钾", appearanceTrait: "深紫红色", color: RGBAColor(r: 168, g: 24, b: 152, a: 0.68), bottleStyle: .brownLightProof, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.08, waterMolPerPour: 7.70, viscosity: 1.05, density: 1.04),
        "KSCN": SolutionSubstance(id: "KSCN", formula: "KSCN", sortKey: "KSCN", name: "硫氰化钾溶液", shortName: "硫氰化钾", appearanceTrait: "无色检验液", color: RGBAColor(r: 205, g: 222, b: 242, a: 0.24), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 2, molPerPour: 0.20, waterMolPerPour: 7.60, viscosity: 1.03, density: 1.04),
        "Na2CO3": SolutionSubstance(id: "Na2CO3", formula: "Na₂CO₃", sortKey: "Na2CO3", name: "碳酸钠溶液", shortName: "纯碱", appearanceTrait: "胶塞·纯碱", color: RGBAColor(r: 208, g: 222, b: 248, a: 0.26), bottleStyle: .rubberStopperAlkali, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.21, waterMolPerPour: 7.55, viscosity: 1.16, density: 1.10),
        "NaOH": SolutionSubstance(id: "NaOH", formula: "NaOH", sortKey: "NaOH", name: "氢氧化钠溶液", shortName: "氢氧化钠", appearanceTrait: "胶塞·强碱", color: RGBAColor(r: 206, g: 218, b: 252, a: 0.25), bottleStyle: .rubberStopperAlkali, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.28, waterMolPerPour: 7.50, viscosity: 1.26, density: 1.14),
        "Phenol": SolutionSubstance(id: "Phenol", formula: "酚酞", sortKey: "Phenol", name: "酚酞指示剂", shortName: "酚酞", appearanceTrait: "碱变玫红", color: RGBAColor(r: 220, g: 232, b: 248, a: 0.22), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 1, molPerPour: 0.02, waterMolPerPour: 1.50, viscosity: 1.02, density: 0.95),
        // Extended Lab Solutions (Inorganic + Organic + Liquid Elements)
        "BaOH2": SolutionSubstance(id: "BaOH2", formula: "Ba(OH)₂", sortKey: "Ba(OH)2", name: "氢氧化钡溶液", shortName: "氢氧化钡", appearanceTrait: "强碱溶液", color: RGBAColor(r: 212, g: 226, b: 246, a: 0.26), bottleStyle: .rubberStopperAlkali, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.14, waterMolPerPour: 7.65, viscosity: 1.08, density: 1.06),
        "Br2": SolutionSubstance(id: "Br2", formula: "Br₂(l)", sortKey: "Br2", name: "液溴/溴水", shortName: "液溴", appearanceTrait: "深红棕发烟", color: RGBAColor(r: 168, g: 42, b: 16, a: 0.78), bottleStyle: .brownLightProof, hasFumes: true, fumeColor: .orange.opacity(0.8), priority: 6, molPerPour: 0.30, waterMolPerPour: 4.00, viscosity: 1.12, density: 3.12),
        "C2H5OH": SolutionSubstance(id: "C2H5OH", formula: "C₂H₅OH", sortKey: "C2H5OH", name: "无水乙醇", shortName: "乙醇", appearanceTrait: "有机溶剂", color: RGBAColor(r: 215, g: 232, b: 250, a: 0.22), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 2, molPerPour: 1.50, waterMolPerPour: 0.50, viscosity: 1.10, density: 0.79),
        "CH3COOH": SolutionSubstance(id: "CH3COOH", formula: "CH₃COOH", sortKey: "CH3COOH", name: "醋酸溶液", shortName: "醋酸", appearanceTrait: "弱酸·食醋", color: RGBAColor(r: 206, g: 226, b: 248, a: 0.25), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.30, waterMolPerPour: 7.40, viscosity: 1.12, density: 1.05),
        "CuCl2": SolutionSubstance(id: "CuCl2", formula: "CuCl₂", sortKey: "CuCl2", name: "氯化铜溶液", shortName: "氯化铜", appearanceTrait: "蓝绿透明", color: RGBAColor(r: 20, g: 178, b: 152, a: 0.62), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.16, waterMolPerPour: 7.60, viscosity: 1.12, density: 1.14),
        "FeSO4": SolutionSubstance(id: "FeSO4", formula: "FeSO₄", sortKey: "FeSO4", name: "硫酸亚铁溶液", shortName: "硫酸亚铁", appearanceTrait: "浅绿还原", color: RGBAColor(r: 110, g: 214, b: 156, a: 0.42), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 4, molPerPour: 0.18, waterMolPerPour: 7.60, viscosity: 1.10, density: 1.10),
        "HF": SolutionSubstance(id: "HF", formula: "HF", sortKey: "HF", name: "氢氟酸", shortName: "氢氟酸", appearanceTrait: "腐蚀玻璃", color: RGBAColor(r: 204, g: 232, b: 246, a: 0.28), bottleStyle: .clearGlass, hasFumes: true, fumeColor: .white.opacity(0.6), priority: 4, molPerPour: 0.30, waterMolPerPour: 7.40, viscosity: 1.02, density: 1.08),
        "Hg": SolutionSubstance(id: "Hg", formula: "Hg(l)", sortKey: "Hg", name: "液态汞(水银)", shortName: "水银", appearanceTrait: "银白重液态", color: RGBAColor(r: 188, g: 198, b: 212, a: 0.92), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 6, molPerPour: 0.45, waterMolPerPour: 0.0, viscosity: 1.55, density: 13.55),
        "K2Cr2O7": SolutionSubstance(id: "K2Cr2O7", formula: "K₂Cr₂O₇", sortKey: "K2Cr2O7", name: "重铬酸钾溶液", shortName: "重铬酸钾", appearanceTrait: "橙红强氧化", color: RGBAColor(r: 249, g: 115, b: 22, a: 0.72), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 5, molPerPour: 0.10, waterMolPerPour: 7.65, viscosity: 1.06, density: 1.06),
        "KI": SolutionSubstance(id: "KI", formula: "KI", sortKey: "KI", name: "碘化钾溶液", shortName: "碘化钾", appearanceTrait: "无色碘化钾", color: RGBAColor(r: 202, g: 224, b: 246, a: 0.25), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.22, waterMolPerPour: 7.55, viscosity: 1.04, density: 1.08),
        "KOH": SolutionSubstance(id: "KOH", formula: "KOH", sortKey: "KOH", name: "氢氧化钾溶液", shortName: "氢氧化钾", appearanceTrait: "强碱苛性钾", color: RGBAColor(r: 206, g: 220, b: 250, a: 0.26), bottleStyle: .rubberStopperAlkali, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.28, waterMolPerPour: 7.50, viscosity: 1.24, density: 1.14),
        "NH3H2O": SolutionSubstance(id: "NH3H2O", formula: "NH₃·H₂O", sortKey: "NH3·H2O", name: "氨水", shortName: "氨水", appearanceTrait: "刺激弱碱", color: RGBAColor(r: 205, g: 228, b: 248, a: 0.25), bottleStyle: .clearGlass, hasFumes: true, fumeColor: .white.opacity(0.6), priority: 3, molPerPour: 0.30, waterMolPerPour: 7.40, viscosity: 1.04, density: 0.94),
        "Na2S": SolutionSubstance(id: "Na2S", formula: "Na₂S", sortKey: "Na2S", name: "硫化钠溶液", shortName: "硫化钠", appearanceTrait: "硫离子源", color: RGBAColor(r: 218, g: 226, b: 186, a: 0.30), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 3, molPerPour: 0.20, waterMolPerPour: 7.55, viscosity: 1.08, density: 1.07),
        "NaClO": SolutionSubstance(id: "NaClO", formula: "NaClO", sortKey: "NaClO", name: "次氯酸钠(84)", shortName: "84消毒液", appearanceTrait: "强氧化漂白", color: RGBAColor(r: 236, g: 242, b: 198, a: 0.32), bottleStyle: .brownLightProof, hasFumes: false, fumeColor: .clear, priority: 4, molPerPour: 0.22, waterMolPerPour: 7.50, viscosity: 1.08, density: 1.10),
        "PbNO32": SolutionSubstance(id: "PbNO32", formula: "Pb(NO₃)₂", sortKey: "Pb(NO3)2", name: "硝酸铅溶液", shortName: "硝酸铅", appearanceTrait: "黄金雨试剂", color: RGBAColor(r: 204, g: 222, b: 244, a: 0.26), bottleStyle: .clearGlass, hasFumes: false, fumeColor: .clear, priority: 4, molPerPour: 0.16, waterMolPerPour: 7.60, viscosity: 1.08, density: 1.18)
    ]

    // MARK: - 9 Metals + 7 Textbook Solids (16 Solids Total, Sorted A -> Z)
    static let metals: [String: MetalSubstance] = [
        // Metals (A-Z)
        "Ag": MetalSubstance(id: "Ag", symbol: "Ag", sortKey: "Ag", name: "金属银", category: .metal, appearanceTrait: "亮白镜面", density: 10.49, highlight: .white, baseColor: Color(red: 0.91, green: 0.93, blue: 0.96), shadowColor: Color(red: 0.54, green: 0.59, blue: 0.66), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.4),
        "Al": MetalSubstance(id: "Al", symbol: "Al", sortKey: "Al", name: "金属铝", category: .metal, appearanceTrait: "银灰轻质", density: 2.70, highlight: .white, baseColor: Color(red: 0.80, green: 0.84, blue: 0.88), shadowColor: Color(red: 0.39, green: 0.45, blue: 0.55), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.5),
        "Ca": MetalSubstance(id: "Ca", symbol: "Ca", sortKey: "Ca", name: "金属钙", category: .metal, appearanceTrait: "银白活泼", density: 1.55, highlight: .white, baseColor: Color(red: 0.86, green: 0.89, blue: 0.93), shadowColor: Color(red: 0.49, green: 0.54, blue: 0.61), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.6),
        "Cu": MetalSubstance(id: "Cu", symbol: "Cu", sortKey: "Cu", name: "金属铜", category: .metal, appearanceTrait: "紫红光泽", density: 8.96, highlight: Color(red: 0.99, green: 0.73, blue: 0.46), baseColor: Color(red: 0.85, green: 0.47, blue: 0.27), shadowColor: Color(red: 0.48, green: 0.18, blue: 0.07), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.8),
        "Fe": MetalSubstance(id: "Fe", symbol: "Fe", sortKey: "Fe", name: "金属铁", category: .metal, appearanceTrait: "灰黑刚硬", density: 7.87, highlight: Color(red: 0.80, green: 0.84, blue: 0.88), baseColor: Color(red: 0.39, green: 0.45, blue: 0.55), shadowColor: Color(red: 0.12, green: 0.16, blue: 0.23), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.8),
        "K": MetalSubstance(id: "K", symbol: "K", sortKey: "K", name: "金属钾", category: .metal, appearanceTrait: "极软·紫焰", density: 0.86, highlight: .white, baseColor: Color(red: 0.93, green: 0.95, blue: 0.97), shadowColor: Color(red: 0.60, green: 0.65, blue: 0.71), hasWaxySheen: true, dropCount: 2, molPerPellet: 0.025, pelletRadius: 11.2),
        "Mg": MetalSubstance(id: "Mg", symbol: "Mg", sortKey: "Mg", name: "金属镁", category: .metal, appearanceTrait: "亮银光泽", density: 1.74, highlight: .white, baseColor: Color(red: 0.89, green: 0.91, blue: 0.94), shadowColor: Color(red: 0.55, green: 0.60, blue: 0.68), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.2),
        "Na": MetalSubstance(id: "Na", symbol: "Na", sortKey: "Na", name: "金属钠", category: .metal, appearanceTrait: "银白质软", density: 0.97, highlight: .white, baseColor: Color(red: 0.95, green: 0.96, blue: 0.98), shadowColor: Color(red: 0.58, green: 0.64, blue: 0.72), hasWaxySheen: true, dropCount: 2, molPerPellet: 0.025, pelletRadius: 11.2),
        "Zn": MetalSubstance(id: "Zn", symbol: "Zn", sortKey: "Zn", name: "金属锌", category: .metal, appearanceTrait: "青白金属", density: 7.14, highlight: Color(red: 0.93, green: 0.96, blue: 0.98), baseColor: Color(red: 0.62, green: 0.70, blue: 0.78), shadowColor: Color(red: 0.28, green: 0.33, blue: 0.41), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.8),
        // Classic Textbook Compound Solids (A-Z)
        "CaCO3": MetalSubstance(id: "CaCO3", symbol: "CaCO₃", sortKey: "CaCO3", name: "碳酸钙", category: .compoundSolid, appearanceTrait: "白色大理石", density: 2.71, highlight: .white, baseColor: Color(red: 0.90, green: 0.91, blue: 0.92), shadowColor: Color(red: 0.61, green: 0.64, blue: 0.69), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.4),
        "CaO": MetalSubstance(id: "CaO", symbol: "CaO", sortKey: "CaO", name: "氧化钙", category: .compoundSolid, appearanceTrait: "白色生石灰", density: 3.34, highlight: .white, baseColor: Color(red: 0.95, green: 0.96, blue: 0.96), shadowColor: Color(red: 0.63, green: 0.63, blue: 0.67), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.5),
        "CuO": MetalSubstance(id: "CuO", symbol: "CuO", sortKey: "CuO", name: "氧化铜", category: .compoundSolid, appearanceTrait: "黑色粉末", density: 6.31, highlight: Color(red: 0.32, green: 0.32, blue: 0.36), baseColor: Color(red: 0.15, green: 0.15, blue: 0.17), shadowColor: .black, hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.0),
        "Fe2O3": MetalSubstance(id: "Fe2O3", symbol: "Fe₂O₃", sortKey: "Fe2O3", name: "氧化铁", category: .compoundSolid, appearanceTrait: "红棕铁锈", density: 5.24, highlight: Color(red: 0.92, green: 0.35, blue: 0.05), baseColor: Color(red: 0.60, green: 0.20, blue: 0.07), shadowColor: Color(red: 0.26, green: 0.08, blue: 0.03), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.2),
        "MnO2": MetalSubstance(id: "MnO2", symbol: "MnO₂", sortKey: "MnO2", name: "二氧化锰", category: .compoundSolid, appearanceTrait: "黑色催化剂", density: 5.03, highlight: Color(red: 0.29, green: 0.33, blue: 0.39), baseColor: Color(red: 0.12, green: 0.16, blue: 0.22), shadowColor: .black, hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 9.8),
        "Na2O2": MetalSubstance(id: "Na2O2", symbol: "Na₂O₂", sortKey: "Na2O2", name: "过氧化钠", category: .compoundSolid, appearanceTrait: "淡黄供氧", density: 2.80, highlight: Color(red: 1.0, green: 0.98, blue: 0.76), baseColor: Color(red: 0.99, green: 0.88, blue: 0.28), shadowColor: Color(red: 0.79, green: 0.54, blue: 0.02), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.5),
        "NaHCO3": MetalSubstance(id: "NaHCO3", symbol: "NaHCO₃", sortKey: "NaHCO3", name: "碳酸氢钠", category: .compoundSolid, appearanceTrait: "白色小苏打", density: 2.20, highlight: .white, baseColor: Color(red: 0.97, green: 0.98, blue: 0.99), shadowColor: Color(red: 0.80, green: 0.84, blue: 0.88), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 9.8),
        // Extended Periodic Table Elements & Common Compounds
        "Li": MetalSubstance(id: "Li", symbol: "Li", sortKey: "Li", name: "金属锂", category: .metal, appearanceTrait: "最轻碱金属", density: 0.53, highlight: .white, baseColor: Color(white: 0.88), shadowColor: Color(white: 0.55), hasWaxySheen: true, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.4),
        "Rb": MetalSubstance(id: "Rb", symbol: "Rb", sortKey: "Rb", name: "金属铷", category: .metal, appearanceTrait: "遇水剧烈爆", density: 1.53, highlight: .white, baseColor: Color(white: 0.85), shadowColor: Color(white: 0.45), hasWaxySheen: true, dropCount: 2, molPerPellet: 0.025, pelletRadius: 11.0),
        "Cs": MetalSubstance(id: "Cs", symbol: "Cs", sortKey: "Cs", name: "金属铯", category: .metal, appearanceTrait: "淡金极活泼", density: 1.93, highlight: .yellow, baseColor: Color(red: 0.98, green: 0.88, blue: 0.54), shadowColor: Color(red: 0.70, green: 0.45, blue: 0.12), hasWaxySheen: true, dropCount: 2, molPerPellet: 0.025, pelletRadius: 11.2),
        "Ba": MetalSubstance(id: "Ba", symbol: "Ba", sortKey: "Ba", name: "金属钡", category: .metal, appearanceTrait: "活泼碱土", density: 3.51, highlight: .white, baseColor: Color(white: 0.82), shadowColor: Color(white: 0.45), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.8),
        "Au": MetalSubstance(id: "Au", symbol: "Au", sortKey: "Au", name: "黄金", category: .metal, appearanceTrait: "耀眼贵金属", density: 19.30, highlight: Color(red: 1.0, green: 0.94, blue: 0.55), baseColor: Color(red: 0.96, green: 0.62, blue: 0.05), shadowColor: Color(red: 0.58, green: 0.25, blue: 0.05), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.4),
        "Pt": MetalSubstance(id: "Pt", symbol: "Pt", sortKey: "Pt", name: "铂(白金)", category: .metal, appearanceTrait: "极稳贵金属", density: 21.45, highlight: .white, baseColor: Color(white: 0.88), shadowColor: Color(white: 0.42), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.4),
        "C": MetalSubstance(id: "C", symbol: "C", sortKey: "C", name: "木炭/石墨", category: .metal, appearanceTrait: "黑色非金属", density: 2.26, highlight: Color(white: 0.35), baseColor: Color(white: 0.16), shadowColor: .black, hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.4),
        "Si": MetalSubstance(id: "Si", symbol: "Si", sortKey: "Si", name: "晶体硅", category: .metal, appearanceTrait: "灰黑半导体", density: 2.33, highlight: Color(white: 0.78), baseColor: Color(white: 0.32), shadowColor: Color(white: 0.10), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.4),
        "P": MetalSubstance(id: "P", symbol: "P", sortKey: "P", name: "红磷", category: .metal, appearanceTrait: "暗红易燃", density: 2.20, highlight: .red, baseColor: Color(red: 0.72, green: 0.11, blue: 0.11), shadowColor: Color(red: 0.28, green: 0.04, blue: 0.04), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 9.8),
        "S": MetalSubstance(id: "S", symbol: "S", sortKey: "S", name: "硫黄", category: .metal, appearanceTrait: "淡黄非金属", density: 2.07, highlight: Color(red: 1.0, green: 0.94, blue: 0.54), baseColor: Color(red: 0.92, green: 0.70, blue: 0.04), shadowColor: Color(red: 0.52, green: 0.30, blue: 0.05), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.2),
        "I2": MetalSubstance(id: "I2", symbol: "I₂", sortKey: "I2", name: "紫黑碘晶体", category: .metal, appearanceTrait: "紫黑易升华", density: 4.93, highlight: .purple, baseColor: Color(red: 0.30, green: 0.11, blue: 0.58), shadowColor: .black, hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 9.8),
        "CaC2": MetalSubstance(id: "CaC2", symbol: "CaC₂", sortKey: "CaC2", name: "电石(碳化钙)", category: .compoundSolid, appearanceTrait: "遇水产乙炔", density: 2.22, highlight: Color(white: 0.62), baseColor: Color(white: 0.32), shadowColor: Color(white: 0.10), hasWaxySheen: false, dropCount: 3, molPerPellet: 0.025, pelletRadius: 10.6),
        "FeS": MetalSubstance(id: "FeS", symbol: "FeS", sortKey: "FeS", name: "硫化亚铁", category: .compoundSolid, appearanceTrait: "遇酸产H₂S", density: 4.84, highlight: Color(white: 0.45), baseColor: Color(white: 0.24), shadowColor: .black, hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.2),
        "NH4NO3": MetalSubstance(id: "NH4NO3", symbol: "NH₄NO₃", sortKey: "NH4NO3", name: "硝酸铵", category: .compoundSolid, appearanceTrait: "溶水强制冷", density: 1.72, highlight: .white, baseColor: Color(white: 0.96), shadowColor: Color(white: 0.65), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.0),
        "NaOH_s": MetalSubstance(id: "NaOH_s", symbol: "NaOH(s)", sortKey: "NaOH(s)", name: "烧碱固体", category: .compoundSolid, appearanceTrait: "溶水强放热", density: 2.13, highlight: .white, baseColor: Color(white: 0.96), shadowColor: Color(white: 0.72), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.0),
        "CuSO4_5H2O": MetalSubstance(id: "CuSO4_5H2O", symbol: "CuSO₄·5H₂O", sortKey: "CuSO4·5H2O", name: "胆矾蓝晶", category: .compoundSolid, appearanceTrait: "蓝色硫酸铜晶", density: 2.28, highlight: .cyan, baseColor: Color(red: 0.01, green: 0.52, blue: 0.78), shadowColor: Color(red: 0.05, green: 0.29, blue: 0.43), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.4),
        "KClO3": MetalSubstance(id: "KClO3", symbol: "KClO₃", sortKey: "KClO3", name: "氯酸钾", category: .compoundSolid, appearanceTrait: "加热制氧", density: 2.34, highlight: .white, baseColor: Color(white: 0.94), shadowColor: Color(white: 0.65), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.0),
        "P2O5": MetalSubstance(id: "P2O5", symbol: "P₂O₅", sortKey: "P2O5", name: "五氧化二磷", category: .compoundSolid, appearanceTrait: "吸水强放热", density: 2.39, highlight: .white, baseColor: Color(white: 0.96), shadowColor: Color(white: 0.72), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 9.8),
        "SiO2": MetalSubstance(id: "SiO2", symbol: "SiO₂", sortKey: "SiO2", name: "二氧化硅", category: .compoundSolid, appearanceTrait: "石英砂", density: 2.65, highlight: .white, baseColor: Color(white: 0.84), shadowColor: Color(white: 0.50), hasWaxySheen: false, dropCount: 4, molPerPellet: 0.025, pelletRadius: 10.0)
    ]

    // MARK: - 18 Common Elemental & Compound Gases
    static let gases: [GasSubstance] = [
        GasSubstance(id: "H2", formula: "H₂", name: "氢气", trait: "极轻·可燃爆", color: .cyan, cloudColor: .cyan.opacity(0.22), molPerShot: 0.05),
        GasSubstance(id: "O2", formula: "O₂", name: "氧气", trait: "助燃供氧", color: .blue, cloudColor: .blue.opacity(0.22), molPerShot: 0.05),
        GasSubstance(id: "O3", formula: "O₃", name: "臭氧", trait: "淡蓝·强氧化", color: .indigo, cloudColor: .indigo.opacity(0.28), molPerShot: 0.04),
        GasSubstance(id: "N2", formula: "N₂", name: "氮气", trait: "惰性保护气", color: .gray, cloudColor: .gray.opacity(0.20), molPerShot: 0.05),
        GasSubstance(id: "F2", formula: "F₂", name: "氟气", trait: "淡黄·极活泼", color: .yellow, cloudColor: .yellow.opacity(0.32), molPerShot: 0.04),
        GasSubstance(id: "Cl2", formula: "Cl₂", name: "氯气", trait: "黄绿·刺激性", color: .green, cloudColor: .green.opacity(0.42), molPerShot: 0.05),
        GasSubstance(id: "CO2", formula: "CO₂", name: "二氧化碳", trait: "重于空气·灭火", color: .purple, cloudColor: .white.opacity(0.24), molPerShot: 0.05),
        GasSubstance(id: "CO", formula: "CO", name: "一氧化碳", trait: "蓝色火焰可燃", color: .teal, cloudColor: .cyan.opacity(0.20), molPerShot: 0.05),
        GasSubstance(id: "SO2", formula: "SO₂", name: "二氧化硫", trait: "刺激·漂白还原", color: .yellow, cloudColor: .yellow.opacity(0.26), molPerShot: 0.05),
        GasSubstance(id: "H2S", formula: "H₂S", name: "硫化氢", trait: "臭鸡蛋气味", color: .orange, cloudColor: .yellow.opacity(0.24), molPerShot: 0.05),
        GasSubstance(id: "NH3", formula: "NH₃", name: "氨气", trait: "极易溶水·碱性", color: .mint, cloudColor: .mint.opacity(0.26), molPerShot: 0.05),
        GasSubstance(id: "HCl_g", formula: "HCl(g)", name: "氯化氢", trait: "遇氨生白烟", color: .white, cloudColor: .white.opacity(0.34), molPerShot: 0.05),
        GasSubstance(id: "NO", formula: "NO", name: "一氧化氮", trait: "遇氧秒变红棕", color: .gray, cloudColor: .gray.opacity(0.24), molPerShot: 0.05),
        GasSubstance(id: "NO2", formula: "NO₂", name: "二氧化氮", trait: "红棕色刺激气", color: .orange, cloudColor: .orange.opacity(0.52), molPerShot: 0.05),
        GasSubstance(id: "CH4", formula: "CH₄", name: "甲烷", trait: "天然气·可燃爆", color: .orange, cloudColor: .orange.opacity(0.22), molPerShot: 0.05),
        GasSubstance(id: "C2H2", formula: "C₂H₂", name: "乙炔", trait: "明亮火焰可燃", color: .red, cloudColor: .orange.opacity(0.24), molPerShot: 0.05),
        GasSubstance(id: "He", formula: "He", name: "氦气", trait: "稀有惰性气", color: .cyan, cloudColor: .cyan.opacity(0.18), molPerShot: 0.05),
        GasSubstance(id: "Ar", formula: "Ar", name: "氩气", trait: "空气中惰气", color: .indigo, cloudColor: .indigo.opacity(0.18), molPerShot: 0.05)
    ]

    // MARK: - Periodic Table Elements (Interactive 18-Group Layout)
    static let periodicElements: [PeriodicElementItem] = [
        PeriodicElementItem(z: 1, symbol: "H", name: "氢", period: 1, group: 1, familyColor: .green, stateLabel: "气", action: .gas, refId: "H2"),
        PeriodicElementItem(z: 2, symbol: "He", name: "氦", period: 1, group: 18, familyColor: .cyan, stateLabel: "气", action: .gas, refId: "He"),
        PeriodicElementItem(z: 3, symbol: "Li", name: "锂", period: 2, group: 1, familyColor: .red, stateLabel: "固", action: .metal, refId: "Li"),
        PeriodicElementItem(z: 6, symbol: "C", name: "碳", period: 2, group: 14, familyColor: .green, stateLabel: "固", action: .metal, refId: "C"),
        PeriodicElementItem(z: 7, symbol: "N", name: "氮", period: 2, group: 15, familyColor: .green, stateLabel: "气", action: .gas, refId: "N2"),
        PeriodicElementItem(z: 8, symbol: "O", name: "氧", period: 2, group: 16, familyColor: .green, stateLabel: "气", action: .gas, refId: "O2"),
        PeriodicElementItem(z: 9, symbol: "F", name: "氟", period: 2, group: 17, familyColor: .purple, stateLabel: "气", action: .gas, refId: "F2"),
        PeriodicElementItem(z: 11, symbol: "Na", name: "钠", period: 3, group: 1, familyColor: .red, stateLabel: "固", action: .metal, refId: "Na"),
        PeriodicElementItem(z: 12, symbol: "Mg", name: "镁", period: 3, group: 2, familyColor: .orange, stateLabel: "固", action: .metal, refId: "Mg"),
        PeriodicElementItem(z: 13, symbol: "Al", name: "铝", period: 3, group: 13, familyColor: .teal, stateLabel: "固", action: .metal, refId: "Al"),
        PeriodicElementItem(z: 14, symbol: "Si", name: "硅", period: 3, group: 14, familyColor: .yellow, stateLabel: "固", action: .metal, refId: "Si"),
        PeriodicElementItem(z: 15, symbol: "P", name: "磷", period: 3, group: 15, familyColor: .green, stateLabel: "固", action: .metal, refId: "P"),
        PeriodicElementItem(z: 16, symbol: "S", name: "硫", period: 3, group: 16, familyColor: .green, stateLabel: "固", action: .metal, refId: "S"),
        PeriodicElementItem(z: 17, symbol: "Cl", name: "氯", period: 3, group: 17, familyColor: .purple, stateLabel: "气", action: .gas, refId: "Cl2"),
        PeriodicElementItem(z: 18, symbol: "Ar", name: "氩", period: 3, group: 18, familyColor: .cyan, stateLabel: "气", action: .gas, refId: "Ar"),
        PeriodicElementItem(z: 19, symbol: "K", name: "钾", period: 4, group: 1, familyColor: .red, stateLabel: "固", action: .metal, refId: "K"),
        PeriodicElementItem(z: 20, symbol: "Ca", name: "钙", period: 4, group: 2, familyColor: .orange, stateLabel: "固", action: .metal, refId: "Ca"),
        PeriodicElementItem(z: 26, symbol: "Fe", name: "铁", period: 4, group: 8, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Fe"),
        PeriodicElementItem(z: 29, symbol: "Cu", name: "铜", period: 4, group: 11, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Cu"),
        PeriodicElementItem(z: 30, symbol: "Zn", name: "锌", period: 4, group: 12, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Zn"),
        PeriodicElementItem(z: 35, symbol: "Br", name: "溴", period: 4, group: 17, familyColor: .purple, stateLabel: "液", action: .solution, refId: "Br2"),
        PeriodicElementItem(z: 37, symbol: "Rb", name: "铷", period: 5, group: 1, familyColor: .red, stateLabel: "固", action: .metal, refId: "Rb"),
        PeriodicElementItem(z: 47, symbol: "Ag", name: "银", period: 5, group: 11, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Ag"),
        PeriodicElementItem(z: 53, symbol: "I", name: "碘", period: 5, group: 17, familyColor: .purple, stateLabel: "固", action: .metal, refId: "I2"),
        PeriodicElementItem(z: 55, symbol: "Cs", name: "铯", period: 6, group: 1, familyColor: .red, stateLabel: "固", action: .metal, refId: "Cs"),
        PeriodicElementItem(z: 56, symbol: "Ba", name: "钡", period: 6, group: 2, familyColor: .orange, stateLabel: "固", action: .metal, refId: "Ba"),
        PeriodicElementItem(z: 78, symbol: "Pt", name: "铂", period: 6, group: 10, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Pt"),
        PeriodicElementItem(z: 79, symbol: "Au", name: "金", period: 6, group: 11, familyColor: .blue, stateLabel: "固", action: .metal, refId: "Au"),
        PeriodicElementItem(z: 80, symbol: "Hg", name: "汞", period: 6, group: 12, familyColor: .blue, stateLabel: "液", action: .solution, refId: "Hg")
    ]

    static var sortedSolutions: [SolutionSubstance] { solutions.values.sorted { $0.sortKey < $1.sortKey } }
    static var sortedMetals: [MetalSubstance] { metals.values.filter { $0.category == .metal }.sorted { $0.sortKey < $1.sortKey } }
    static var sortedCompoundSolids: [MetalSubstance] { metals.values.filter { $0.category == .compoundSolid }.sorted { $0.sortKey < $1.sortKey } }

    // MARK: - Thermochemical Reaction Matrix (all ratios & ΔH kJ per 1.0 mol solid)
    static let reactions: [String: ReactionRule] = [
        // ---- K ----
        "K+H2O": ReactionRule(reacts: true, equation: "2K + 2H₂O = 2KOH + H₂↑", phenomenon: "钾浮于液面极剧烈燃烧！瞬间紫红火花四溅并高速游动消失", productSolutionName: "氢氧化钾溶液 (KOH)", rate: 1.25, soluteRatio: 1.0, h2Ratio: 0.5, productAqFormula: "KOH", productAqRatio: 1.0, deltaH: -196, bubbleRate: 3.2, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: .purple),
        "K+HCl": ReactionRule(reacts: true, equation: "2K + 2HCl = 2KCl + H₂↑", phenomenon: "钾与稀盐酸极其剧烈反应！伴随紫红色火花与大量白雾", productSolutionName: "氯化钾溶液 (KCl)", rate: 1.40, soluteRatio: 1.0, h2Ratio: 0.5, productAqFormula: "KCl", productAqRatio: 1.0, deltaH: -252, bubbleRate: 3.5, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: .purple),
        "K+H2SO4": ReactionRule(reacts: true, equation: "2K + H₂SO₄ = K₂SO₄ + H₂↑", phenomenon: "钾与稀硫酸极其剧烈反应！浮面紫红火花四溅并放热", productSolutionName: "硫酸钾溶液 (K₂SO₄)", rate: 1.40, soluteRatio: 0.5, h2Ratio: 0.5, productAqFormula: "K₂SO₄", productAqRatio: 0.5, deltaH: -254, bubbleRate: 3.5, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: .purple),
        "K+CuSO4": ReactionRule(reacts: true, equation: "2K + 2H₂O + CuSO₄ = Cu(OH)₂↓ + K₂SO₄ + H₂↑", phenomenon: "钾先与水剧烈反应冒紫火花，同时生成蓝色絮状氢氧化铜沉淀", productSolutionName: "硫酸钾溶液 (K₂SO₄)", precipitateName: "氢氧化铜沉淀 (Cu(OH)₂)", rate: 0.62, soluteRatio: 0.5, waterRatio: 1.0, h2Ratio: 0.5, productAqFormula: "K₂SO₄", productAqRatio: 0.5, productSolidFormula: "Cu(OH)₂", productSolidRatio: 0.5, deltaH: -215, bubbleRate: 2.2, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: .purple, precipitateColor: Color(red: 0.22, green: 0.74, blue: 0.97), targetLiquidColor: RGBAColor(r: 110, g: 195, b: 250, a: 0.30)),

        // ---- Ca ----
        "Ca+H2O": ReactionRule(reacts: true, equation: "Ca + 2H₂O = Ca(OH)₂ + H₂↑", phenomenon: "钙沉底剧烈冒泡产生大量氢气，生成微溶氢氧化钙使溶液变浑浊并明显放热", productSolutionName: "氢氧化钙悬浊液", precipitateName: "氢氧化钙沉淀 (Ca(OH)₂)", rate: 0.34, soluteRatio: 2.0, h2Ratio: 1.0, productSolidFormula: "Ca(OH)₂", productSolidRatio: 1.0, deltaH: -414, bubbleRate: 1.8, precipitateColor: .white),
        "Ca+HCl": ReactionRule(reacts: true, equation: "Ca + 2HCl = CaCl₂ + H₂↑", phenomenon: "钙与稀盐酸剧烈产生大量氢气并迅速溶解放热", productSolutionName: "氯化钙溶液 (CaCl₂)", rate: 0.44, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "CaCl₂", productAqRatio: 1.0, deltaH: -543, bubbleRate: 2.2),
        "Ca+H2SO4": ReactionRule(reacts: true, equation: "Ca + H₂SO₄ = CaSO₄ + H₂↑", phenomenon: "钙与稀硫酸反应产生氢气与微溶白色硫酸钙，附着表面使反应比稀盐酸稍慢", productSolutionName: "硫酸钙悬浊液", precipitateName: "硫酸钙沉淀 (CaSO₄)", rate: 0.18, soluteRatio: 1.0, h2Ratio: 1.0, productSolidFormula: "CaSO₄", productSolidRatio: 1.0, deltaH: -530, bubbleRate: 1.2, precipitateColor: .white),

        // ---- Na ----
        "Na+H2O": ReactionRule(reacts: true, equation: "2Na + 2H₂O = 2NaOH + H₂↑", phenomenon: "钠浮于液面熔成闪亮小球，高速游动冒泡并逐渐反应消失", productSolutionName: "氢氧化钠溶液 (NaOH)", rate: 0.78, soluteRatio: 1.0, h2Ratio: 0.5, productAqFormula: "NaOH", productAqRatio: 1.0, deltaH: -184, bubbleRate: 2.1, dartOnSurface: true, producesSteam: true, producesSparks: true),
        "Na+HCl": ReactionRule(reacts: true, equation: "2Na + 2HCl = 2NaCl + H₂↑", phenomenon: "钠与稀盐酸剧烈反应，浮面疾走冒泡并迅速消耗消失", productSolutionName: "氯化钠溶液 (NaCl)", rate: 1.05, soluteRatio: 1.0, h2Ratio: 0.5, productAqFormula: "NaCl", productAqRatio: 1.0, deltaH: -240, bubbleRate: 2.6, dartOnSurface: true, producesSteam: true, producesSparks: true),
        "Na+H2SO4": ReactionRule(reacts: true, equation: "2Na + H₂SO₄ = Na₂SO₄ + H₂↑", phenomenon: "钠与稀硫酸剧烈反应，浮面疾走、产生大量气泡与火花并消失", productSolutionName: "硫酸钠溶液 (Na₂SO₄)", rate: 1.05, soluteRatio: 0.5, h2Ratio: 0.5, productAqFormula: "Na₂SO₄", productAqRatio: 0.5, deltaH: -242, bubbleRate: 2.6, dartOnSurface: true, producesSteam: true, producesSparks: true),
        "Na+NaOH": ReactionRule(reacts: true, equation: "2Na + 2H₂O = 2NaOH + H₂↑", phenomenon: "钠与溶液中的水剧烈反应，浮面游动冒泡并逐渐消失", productSolutionName: "氢氧化钠溶液 (NaOH)", rate: 0.44, soluteRatio: 0, waterRatio: 1.0, h2Ratio: 0.5, productAqFormula: "NaOH", productAqRatio: 1.0, deltaH: -184, bubbleRate: 1.6, dartOnSurface: true, producesSteam: true),
        "Na+CuSO4": ReactionRule(reacts: true, equation: "2Na + 2H₂O + CuSO₄ = Cu(OH)₂↓ + Na₂SO₄ + H₂↑", phenomenon: "钠浮面游动冒泡并消耗，溶液中生成蓝色絮状氢氧化铜沉淀", productSolutionName: "硫酸钠溶液 (Na₂SO₄)", precipitateName: "氢氧化铜沉淀 (Cu(OH)₂)", rate: 0.46, soluteRatio: 0.5, waterRatio: 1.0, h2Ratio: 0.5, productAqFormula: "Na₂SO₄", productAqRatio: 0.5, productSolidFormula: "Cu(OH)₂", productSolidRatio: 0.5, deltaH: -205, bubbleRate: 1.7, dartOnSurface: true, producesSteam: true, producesSparks: true, precipitateColor: Color(red: 0.22, green: 0.74, blue: 0.97), targetLiquidColor: RGBAColor(r: 110, g: 195, b: 250, a: 0.30)),
        "Na+AgNO3": ReactionRule(reacts: true, equation: "2Na + 2AgNO₃ + H₂O = Ag₂O↓ + 2NaNO₃ + H₂↑", phenomenon: "钠先与水剧烈反应生成 NaOH 与 H₂，随后析出灰褐色氧化银沉淀", productSolutionName: "硝酸钠溶液 (NaNO₃)", precipitateName: "氧化银沉淀 (Ag₂O)", rate: 0.46, soluteRatio: 1.0, waterRatio: 0.5, h2Ratio: 0.5, productAqFormula: "NaNO₃", productAqRatio: 1.0, productSolidFormula: "Ag₂O", productSolidRatio: 0.5, deltaH: -210, bubbleRate: 1.7, dartOnSurface: true, producesSteam: true, producesSparks: true, precipitateColor: Color(red: 0.66, green: 0.64, blue: 0.62)),
        "Na+HNO3": ReactionRule(reacts: true, equation: "Na + 2HNO₃(浓) = NaNO₃ + NO₂↑ + H₂O", phenomenon: "反应极其剧烈！浓硝酸具强氧化性，浮面火花四溅并涌出大量红棕色 NO₂ 气体", productSolutionName: "硝酸钠溶液 (NaNO₃)", rate: 0.64, soluteRatio: 2.0, waterProdRatio: 1.0, no2Ratio: 1.0, productAqFormula: "NaNO₃", productAqRatio: 1.0, deltaH: -260, bubbleRate: 2.5, dartOnSurface: true, producesSteam: true, producesSparks: true, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.56)),

        // ---- Mg ----
        "Mg+H2O": ReactionRule(reacts: true, equation: "Mg + 2H₂O =(△) Mg(OH)₂ + H₂↑", phenomenon: "常温下镁与冷水反应很慢；滑出底部加热丝加热后反应明显加快", productSolutionName: "氢氧化镁悬浊液", rate: 0.02, soluteRatio: 2.0, h2Ratio: 1.0, productSolidFormula: "Mg(OH)₂", productSolidRatio: 1.0, deltaH: -353, bubbleRate: 0.14, heatBoostFactor: 12.0),
        "Mg+HCl": ReactionRule(reacts: true, equation: "Mg + 2HCl = MgCl₂ + H₂↑", phenomenon: "镁粒剧烈冒泡、迅速变小溶解直至消失，绝热体系显著升温", productSolutionName: "氯化镁溶液 (MgCl₂)", rate: 0.34, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "MgCl₂", productAqRatio: 1.0, deltaH: -462, bubbleRate: 1.9),
        "Mg+H2SO4": ReactionRule(reacts: true, equation: "Mg + H₂SO₄ = MgSO₄ + H₂↑", phenomenon: "镁粒剧烈产生大量氢气气泡，迅速溶解消失并强放热", productSolutionName: "硫酸镁溶液 (MgSO₄)", rate: 0.32, soluteRatio: 1.0, h2Ratio: 1.0, productAqFormula: "MgSO₄", productAqRatio: 1.0, deltaH: -467, bubbleRate: 1.8),
        "Mg+NaOH": ReactionRule(reacts: false, equation: "Mg 与 NaOH 溶液不反应", phenomenon: "镁不是两性金属，在氢氧化钠溶液中沉底静止"),
        "Mg+CuSO4": ReactionRule(reacts: true, equation: "Mg + CuSO₄ = MgSO₄ + Cu", phenomenon: "镁粒逐渐溶解消失并析出紫红色铜粉，蓝色溶液按比例变浅", productSolutionName: "硫酸镁溶液 (MgSO₄)", precipitateName: "置换出的金属铜 (Cu)", rate: 0.22, soluteRatio: 1.0, productAqFormula: "MgSO₄", productAqRatio: 1.0, productSolidFormula: "Cu", productSolidRatio: 1.0, deltaH: -532, bubbleRate: 0.25, coatingColor: Color(red: 0.85, green: 0.47, blue: 0.27), precipitateColor: Color(red: 0.76, green: 0.35, blue: 0.17), targetLiquidColor: RGBAColor(r: 185, g: 220, b: 248, a: 0.25)),
        "Mg+AgNO3": ReactionRule(reacts: true, equation: "Mg + 2AgNO₃ = Mg(NO₃)₂ + 2Ag", phenomenon: "镁粒逐渐溶解并析出闪亮银白色金属银微粒", productSolutionName: "硝酸镁溶液 (Mg(NO₃)₂)", precipitateName: "置换出的金属银 (Ag)", rate: 0.24, soluteRatio: 2.0, productAqFormula: "Mg(NO₃)₂", productAqRatio: 1.0, productSolidFormula: "Ag", productSolidRatio: 2.0, deltaH: -678, bubbleRate: 0.15, coatingColor: .white, precipitateColor: Color(red: 0.89, green: 0.91, blue: 0.94)),
        "Mg+HNO3": ReactionRule(reacts: true, equation: "Mg + 4HNO₃(浓) = Mg(NO₃)₂ + 2NO₂↑ + 2H₂O", phenomenon: "剧烈反应，涌出大量红棕色 NO₂ 气体，镁粒迅速溶解消失", productSolutionName: "硝酸镁溶液 (Mg(NO₃)₂)", rate: 0.36, soluteRatio: 4.0, waterProdRatio: 2.0, no2Ratio: 2.0, productAqFormula: "Mg(NO₃)₂", productAqRatio: 1.0, deltaH: -610, bubbleRate: 1.7, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.62)),

        // ---- Al ----
        "Al+H2O": ReactionRule(reacts: false, equation: "Al 常温下与水不反应", phenomenon: "铝表面有致密氧化铝保护膜，常温下沉于水底无明显现象"),
        "Al+HCl": ReactionRule(reacts: true, equation: "2Al + 6HCl = 2AlCl₃ + 3H₂↑", phenomenon: "铝粒表面持续产生密集气泡，逐渐变小溶解直至消失", productSolutionName: "氯化铝溶液 (AlCl₃)", rate: 0.24, soluteRatio: 3.0, h2Ratio: 1.5, productAqFormula: "AlCl₃", productAqRatio: 1.0, deltaH: -531, bubbleRate: 1.4),
        "Al+H2SO4": ReactionRule(reacts: true, equation: "2Al + 3H₂SO₄ = Al₂(SO₄)₃ + 3H₂↑", phenomenon: "铝粒表面持续冒出氢气气泡，逐渐消耗溶解消失", productSolutionName: "硫酸铝溶液 (Al₂(SO₄)₃)", rate: 0.22, soluteRatio: 1.5, h2Ratio: 1.5, productAqFormula: "Al₂(SO₄)₃", productAqRatio: 0.5, deltaH: -534, bubbleRate: 1.2),
        "Al+NaOH": ReactionRule(reacts: true, equation: "2Al + 2NaOH + 2H₂O = 2NaAlO₂ + 3H₂↑", phenomenon: "铝与强碱反应产生大量气泡，铝粒逐渐变小溶解直至消失", productSolutionName: "偏铝酸钠溶液 (NaAlO₂)", rate: 0.24, soluteRatio: 1.0, waterRatio: 1.0, h2Ratio: 1.5, productAqFormula: "NaAlO₂", productAqRatio: 1.0, deltaH: -415, bubbleRate: 1.45),
        "Al+CuSO4": ReactionRule(reacts: true, equation: "2Al + 3CuSO₄ = Al₂(SO₄)₃ + 3Cu", phenomenon: "铝粒逐渐反应消失并析出紫红色铜，蓝色溶液按消耗比例褪色", productSolutionName: "硫酸铝溶液 (Al₂(SO₄)₃)", precipitateName: "置换出的金属铜 (Cu)", rate: 0.18, soluteRatio: 1.5, productAqFormula: "Al₂(SO₄)₃", productAqRatio: 0.5, productSolidFormula: "Cu", productSolidRatio: 1.5, deltaH: -628, bubbleRate: 0.08, coatingColor: Color(red: 0.85, green: 0.47, blue: 0.27), precipitateColor: Color(red: 0.76, green: 0.35, blue: 0.17), targetLiquidColor: RGBAColor(r: 185, g: 220, b: 248, a: 0.25)),
        "Al+AgNO3": ReactionRule(reacts: true, equation: "Al + 3AgNO₃ = Al(NO₃)₃ + 3Ag", phenomenon: "铝粒逐渐反应消失，析出银白色金属银沉积于杯底", productSolutionName: "硝酸铝溶液 (Al(NO₃)₃)", precipitateName: "置换出的金属银 (Ag)", rate: 0.18, soluteRatio: 3.0, productAqFormula: "Al(NO₃)₃", productAqRatio: 1.0, productSolidFormula: "Ag", productSolidRatio: 3.0, deltaH: -846, coatingColor: .white, precipitateColor: Color(red: 0.89, green: 0.91, blue: 0.94)),
        "Al+HNO3": ReactionRule(
            reacts: false, equation: "Al 遇浓 HNO₃ 发生钝化（加热可解除）",
            phenomenon: "常温下形成致密氧化膜阻止反应；底部滑出加热丝升温至 60°C 以上即可剧烈反应",
            isPassivated: true, heatActivationTemp: 60,
            heatedOverride: ReactionRule(reacts: true, equation: "Al + 6HNO₃(浓) =(△) Al(NO₃)₃ + 3NO₂↑ + 3H₂O", phenomenon: "加热解除钝化！铝与浓硝酸剧烈反应，涌出红棕色 NO₂ 气体并溶解", productSolutionName: "硝酸铝溶液 (Al(NO₃)₃)", rate: 0.30, soluteRatio: 6.0, waterProdRatio: 3.0, no2Ratio: 3.0, productAqFormula: "Al(NO₃)₃", productAqRatio: 1.0, deltaH: -740, bubbleRate: 1.5, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.62))
        ),

        // ---- Zn ----
        "Zn+H2O": ReactionRule(reacts: false, equation: "Zn 常温下与水不反应", phenomenon: "锌粒沉于杯底，与常温冷水无明显反应"),
        "Zn+HCl": ReactionRule(reacts: true, equation: "Zn + 2HCl = ZnCl₂ + H₂↑", phenomenon: "锌粒表面平稳冒泡并逐渐缩小消失（可用火柴点燃上方氢气）", productSolutionName: "氯化锌溶液 (ZnCl₂)", rate: 0.22, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "ZnCl₂", productAqRatio: 1.0, deltaH: -153, bubbleRate: 1.25),
        "Zn+H2SO4": ReactionRule(reacts: true, equation: "Zn + H₂SO₄ = ZnSO₄ + H₂↑", phenomenon: "锌粒表面平稳产生氢气气泡，逐渐溶解直至消失或酸耗尽", productSolutionName: "硫酸锌溶液 (ZnSO₄)", rate: 0.20, soluteRatio: 1.0, h2Ratio: 1.0, productAqFormula: "ZnSO₄", productAqRatio: 1.0, deltaH: -154, bubbleRate: 1.2),
        "Zn+NaOH": ReactionRule(
            reacts: false, equation: "Zn 与常温稀 NaOH 几乎不反应（加热可反应）",
            phenomenon: "常温下无明显现象；滑出底部加热丝升温至 55°C 以上可产生氢气",
            heatActivationTemp: 55,
            heatedOverride: ReactionRule(reacts: true, equation: "Zn + 2NaOH =(△) Na₂ZnO₂ + H₂↑", phenomenon: "加热后锌与氢氧化钠反应，持续冒出氢气气泡并逐渐溶解", productSolutionName: "锌酸钠溶液 (Na₂ZnO₂)", rate: 0.16, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "Na₂ZnO₂", productAqRatio: 1.0, deltaH: -95, bubbleRate: 1.0)
        ),
        "Zn+CuSO4": ReactionRule(reacts: true, equation: "Zn + CuSO₄ = ZnSO₄ + Cu", phenomenon: "锌粒逐渐溶解消失并析出紫红色铜，蓝色溶液逐渐变为无色", productSolutionName: "硫酸锌溶液 (ZnSO₄)", precipitateName: "置换出的金属铜 (Cu)", rate: 0.19, soluteRatio: 1.0, productAqFormula: "ZnSO₄", productAqRatio: 1.0, productSolidFormula: "Cu", productSolidRatio: 1.0, deltaH: -217, coatingColor: Color(red: 0.85, green: 0.47, blue: 0.27), precipitateColor: Color(red: 0.76, green: 0.35, blue: 0.17), targetLiquidColor: RGBAColor(r: 188, g: 222, b: 248, a: 0.25)),
        "Zn+AgNO3": ReactionRule(reacts: true, equation: "Zn + 2AgNO₃ = Zn(NO₃)₂ + 2Ag", phenomenon: "锌粒逐渐消耗溶解，析出闪亮银白色金属银", productSolutionName: "硝酸锌溶液 (Zn(NO₃)₂)", precipitateName: "置换出的金属银 (Ag)", rate: 0.20, soluteRatio: 2.0, productAqFormula: "Zn(NO₃)₂", productAqRatio: 1.0, productSolidFormula: "Ag", productSolidRatio: 2.0, deltaH: -365, coatingColor: .white, precipitateColor: Color(red: 0.89, green: 0.91, blue: 0.94)),
        "Zn+HNO3": ReactionRule(reacts: true, equation: "Zn + 4HNO₃(浓) = Zn(NO₃)₂ + 2NO₂↑ + 2H₂O", phenomenon: "反应剧烈，涌出红棕色 NO₂ 气体，锌粒溶解消失并放热", productSolutionName: "硝酸锌溶液 (Zn(NO₃)₂)", rate: 0.28, soluteRatio: 4.0, waterProdRatio: 2.0, no2Ratio: 2.0, productAqFormula: "Zn(NO₃)₂", productAqRatio: 1.0, deltaH: -310, bubbleRate: 1.45, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.60)),

        // ---- Fe ----
        "Fe+H2O": ReactionRule(reacts: false, equation: "Fe 常温水中短时间不反应", phenomenon: "铁粒沉于水底，短时间内无明显反应现象"),
        "Fe+HCl": ReactionRule(reacts: true, equation: "Fe + 2HCl = FeCl₂ + H₂↑", phenomenon: "铁粒缓慢冒泡并逐渐溶解消失，溶液随反应进度变为浅绿色", productSolutionName: "氯化亚铁溶液 (FeCl₂)", rate: 0.060, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "FeCl₂", productAqRatio: 1.0, deltaH: -89, bubbleRate: 0.45, targetLiquidColor: RGBAColor(r: 90, g: 224, b: 152, a: 0.44)),
        "Fe+H2SO4": ReactionRule(reacts: true, equation: "Fe + H₂SO₄ = FeSO₄ + H₂↑", phenomenon: "铁粒缓慢冒泡并逐渐溶解消失，溶液随反应进度变为浅绿色", productSolutionName: "硫酸亚铁溶液 (FeSO₄)", rate: 0.055, soluteRatio: 1.0, h2Ratio: 1.0, productAqFormula: "FeSO₄", productAqRatio: 1.0, deltaH: -89, bubbleRate: 0.42, targetLiquidColor: RGBAColor(r: 90, g: 224, b: 152, a: 0.44)),
        "Fe+NaOH": ReactionRule(reacts: false, equation: "Fe 与 NaOH 溶液不反应", phenomenon: "铁粒沉于杯底，与氢氧化钠溶液不发生反应"),
        "Fe+CuSO4": ReactionRule(reacts: true, equation: "Fe + CuSO₄ = FeSO₄ + Cu", phenomenon: "湿法炼铜：铁粒逐渐消耗并析出紫红色铜，蓝色溶液按比例变为浅绿色", productSolutionName: "硫酸亚铁溶液 (FeSO₄)", precipitateName: "置换出的金属铜 (Cu)", rate: 0.075, soluteRatio: 1.0, productAqFormula: "FeSO₄", productAqRatio: 1.0, productSolidFormula: "Cu", productSolidRatio: 1.0, deltaH: -154, coatingColor: Color(red: 0.85, green: 0.47, blue: 0.27), precipitateColor: Color(red: 0.76, green: 0.35, blue: 0.17), targetLiquidColor: RGBAColor(r: 84, g: 218, b: 148, a: 0.46)),
        "Fe+AgNO3": ReactionRule(reacts: true, equation: "Fe + 2AgNO₃ = Fe(NO₃)₂ + 2Ag", phenomenon: "铁粒逐渐溶解并析出银白色金属银，溶液按比例变为浅绿色", productSolutionName: "硝酸亚铁溶液 (Fe(NO₃)₂)", precipitateName: "置换出的金属银 (Ag)", rate: 0.080, soluteRatio: 2.0, productAqFormula: "Fe(NO₃)₂", productAqRatio: 1.0, productSolidFormula: "Ag", productSolidRatio: 2.0, deltaH: -301, coatingColor: .white, precipitateColor: Color(red: 0.89, green: 0.91, blue: 0.94), targetLiquidColor: RGBAColor(r: 90, g: 224, b: 152, a: 0.44)),
        "Fe+FeCl3": ReactionRule(reacts: true, equation: "2FeCl₃ + Fe = 3FeCl₂", phenomenon: "归中反应：铁粒缓慢溶解，棕黄色氯化铁溶液逐渐变为浅绿色！", productSolutionName: "氯化亚铁溶液 (FeCl₂)", rate: 0.085, soluteRatio: 2.0, productAqFormula: "FeCl₂", productAqRatio: 3.0, deltaH: -148, targetLiquidColor: RGBAColor(r: 90, g: 224, b: 152, a: 0.46)),
        "Fe+HNO3": ReactionRule(
            reacts: false, equation: "Fe 遇浓 HNO₃ 发生钝化（加热可解除）",
            phenomenon: "常温下铁表面形成致密氧化膜阻止反应；底部滑出加热丝升温至 60°C 以上即可反应",
            isPassivated: true, heatActivationTemp: 60,
            heatedOverride: ReactionRule(reacts: true, equation: "Fe + 6HNO₃(浓) =(△) Fe(NO₃)₃ + 3NO₂↑ + 3H₂O", phenomenon: "加热解除钝化！铁与浓硝酸剧烈反应，涌出红棕色 NO₂ 气体，溶液变棕黄色", productSolutionName: "硝酸铁溶液 (Fe(NO₃)₃)", rate: 0.28, soluteRatio: 6.0, waterProdRatio: 3.0, no2Ratio: 3.0, productAqFormula: "Fe(NO₃)₃", productAqRatio: 1.0, deltaH: -380, bubbleRate: 1.45, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.62), targetLiquidColor: RGBAColor(r: 215, g: 155, b: 45, a: 0.50))
        ),

        // ---- Cu & Ag ----
        "Cu+H2O": ReactionRule(reacts: false, equation: "Cu 与水不反应", phenomenon: "铜化学性质较稳定，沉于水底无现象"),
        "Cu+HCl": ReactionRule(reacts: false, equation: "Cu 与稀 HCl 不反应", phenomenon: "铜位于金属活动性顺序氢之后，不能置换出稀盐酸中的氢"),
        "Cu+H2SO4": ReactionRule(reacts: false, equation: "Cu 与稀 H₂SO₄ 不反应", phenomenon: "铜位于金属活动性顺序氢之后，不能置换出稀硫酸中的氢"),
        "Cu+NaOH": ReactionRule(reacts: false, equation: "Cu 与 NaOH 溶液不反应", phenomenon: "铜粒沉于杯底，不与氢氧化钠溶液反应"),
        "Cu+CuSO4": ReactionRule(reacts: false, equation: "Cu 与 CuSO₄ 溶液不反应", phenomenon: "同种金属与盐溶液不发生置换反应"),
        "Cu+AgNO3": ReactionRule(reacts: true, equation: "Cu + 2AgNO₃ = Cu(NO₃)₂ + 2Ag", phenomenon: "铜粒逐渐消耗并析出银白色金属银，无色溶液按比例变为天蓝色", productSolutionName: "硝酸铜溶液 (Cu(NO₃)₂)", precipitateName: "置换出的金属银 (Ag)", rate: 0.17, soluteRatio: 2.0, productAqFormula: "Cu(NO₃)₂", productAqRatio: 1.0, productSolidFormula: "Ag", productSolidRatio: 2.0, deltaH: -147, coatingColor: .white, precipitateColor: Color(red: 0.89, green: 0.91, blue: 0.94), targetLiquidColor: RGBAColor(r: 36, g: 168, b: 255, a: 0.54)),
        "Cu+HNO3": ReactionRule(reacts: true, equation: "Cu + 4HNO₃(浓) = Cu(NO₃)₂ + 2NO₂↑ + 2H₂O", phenomenon: "铜粒剧烈反应溶解直至消失，涌出红棕色 NO₂ 气体，溶液变蓝绿色", productSolutionName: "硝酸铜溶液 (Cu(NO₃)₂)", rate: 0.28, soluteRatio: 4.0, waterProdRatio: 2.0, no2Ratio: 2.0, productAqFormula: "Cu(NO₃)₂", productAqRatio: 1.0, deltaH: -155, bubbleRate: 1.4, gasColor: Color(red: 0.88, green: 0.35, blue: 0.12, opacity: 0.64), targetLiquidColor: RGBAColor(r: 20, g: 184, b: 178, a: 0.54)),
        "Cu+FeCl3": ReactionRule(reacts: true, equation: "2FeCl₃ + Cu = 2FeCl₂ + CuCl₂", phenomenon: "印刷电路板刻蚀反应：铜粒溶解，棕黄色溶液变为蓝绿色！", productSolutionName: "氯化亚铁与氯化铜混合液", rate: 0.19, soluteRatio: 2.0, productAqFormula: "CuCl₂", productAqRatio: 1.0, deltaH: -120, targetLiquidColor: RGBAColor(r: 24, g: 175, b: 165, a: 0.52)),
        "Ag+HNO3": ReactionRule(reacts: true, equation: "Ag + 2HNO₃(浓) = AgNO₃ + NO₂↑ + H₂O", phenomenon: "银与浓硝酸剧烈反应溶解，涌出红棕色 NO₂ 气体", productSolutionName: "硝酸银溶液 (AgNO₃)", rate: 0.25, soluteRatio: 2.0, waterProdRatio: 1.0, no2Ratio: 1.0, productAqFormula: "AgNO₃", productAqRatio: 1.0, deltaH: -75, bubbleRate: 1.2, gasColor: Color(red: 0.88, green: 0.35, blue: 0.12, opacity: 0.60)),
        "Ag+HCl": ReactionRule(reacts: false, equation: "Ag 与稀 HCl 不反应", phenomenon: "银位于金属活动性顺序氢之后，非常稳定"),

        // ---- Textbook Compound Solids ----
        "CaCO3+HCl": ReactionRule(reacts: true, equation: "CaCO₃ + 2HCl = CaCl₂ + H₂O + CO₂↑", phenomenon: "实验室制二氧化碳：大理石迅速冒泡溶解，产生大量 CO₂ 气体！", productSolutionName: "氯化钙溶液 (CaCl₂)", rate: 0.30, soluteRatio: 2.0, waterProdRatio: 1.0, co2Ratio: 1.0, productAqFormula: "CaCl₂", productAqRatio: 1.0, deltaH: -16, bubbleRate: 1.8),
        "CaO+H2O": ReactionRule(reacts: true, equation: "CaO + H₂O = Ca(OH)₂", phenomenon: "生石灰遇水剧烈放热！固体化开变浑浊，溶液温度迅速升高", productSolutionName: "氢氧化钙悬浊液", precipitateName: "氢氧化钙 (Ca(OH)₂)", rate: 0.32, soluteRatio: 1.0, productSolidFormula: "Ca(OH)₂", productSolidRatio: 1.0, deltaH: -65, bubbleRate: 0.4, producesSteam: true, precipitateColor: .white),
        "CuO+HCl": ReactionRule(reacts: true, equation: "CuO + 2HCl = CuCl₂ + H₂O", phenomenon: "黑色氧化铜常温缓慢溶解（加热明显加快），无色溶液变为蓝绿色！", productSolutionName: "氯化铜溶液 (CuCl₂)", rate: 0.065, soluteRatio: 2.0, waterProdRatio: 1.0, productAqFormula: "CuCl₂", productAqRatio: 1.0, deltaH: -63, targetLiquidColor: RGBAColor(r: 24, g: 178, b: 175, a: 0.56)),
        "CuO+H2SO4": ReactionRule(reacts: true, equation: "CuO + H₂SO₄ = CuSO₄ + H₂O", phenomenon: "黑色氧化铜常温缓慢溶解（加热加快），无色稀硫酸变为天蓝色！", productSolutionName: "硫酸铜溶液 (CuSO₄)", rate: 0.065, soluteRatio: 1.0, waterProdRatio: 1.0, productAqFormula: "CuSO₄", productAqRatio: 1.0, deltaH: -64, targetLiquidColor: RGBAColor(r: 32, g: 160, b: 255, a: 0.56)),
        "Fe2O3+HCl": ReactionRule(reacts: true, equation: "Fe₂O₃ + 6HCl = 2FeCl₃ + 3H₂O", phenomenon: "除铁锈：红棕色氧化铁常温缓慢溶解（加热加快），溶液渐变为棕黄色！", productSolutionName: "氯化铁溶液 (FeCl₃)", rate: 0.052, soluteRatio: 6.0, waterProdRatio: 3.0, productAqFormula: "FeCl₃", productAqRatio: 2.0, deltaH: -98, targetLiquidColor: RGBAColor(r: 218, g: 148, b: 28, a: 0.58)),
        "MnO2+H2O2": ReactionRule(reacts: true, isCatalyst: true, equation: "2H₂O₂ =(MnO₂) 2H₂O + O₂↑", phenomenon: "实验室制氧气：黑色二氧化锰催化双氧水剧烈喷涌大量 O₂ 气泡（催化剂质量不变）！", productSolutionName: "水 (H₂O)", rate: 0.88, soluteRatio: 2.0, waterProdRatio: 2.0, o2Ratio: 1.0, deltaH: -196, bubbleRate: 3.0, producesSteam: true),
        "Na2O2+H2O": ReactionRule(reacts: true, equation: "2Na₂O₂ + 2H₂O = 4NaOH + O₂↑", phenomenon: "淡黄色过氧化钠遇水极剧烈放出大量氧气并强放热，生成氢氧化钠！", productSolutionName: "氢氧化钠溶液 (NaOH)", rate: 0.82, soluteRatio: 1.0, o2Ratio: 0.5, productAqFormula: "NaOH", productAqRatio: 2.0, deltaH: -145, bubbleRate: 2.6, producesSteam: true),
        "NaHCO3+HCl": ReactionRule(reacts: true, equation: "NaHCO₃ + HCl = NaCl + H₂O + CO₂↑", phenomenon: "小苏打遇稀盐酸瞬间剧烈冒泡，产生大量 CO₂ 气体并迅速溶解！", productSolutionName: "氯化钠溶液 (NaCl)", rate: 0.92, soluteRatio: 1.0, waterProdRatio: 1.0, co2Ratio: 1.0, productAqFormula: "NaCl", productAqRatio: 1.0, deltaH: -14, bubbleRate: 2.8)
    ]

    static func resolveReaction(metalId: String, solutionId: String, temperature: Double, hasAquaRegia: Bool = false) -> ReactionRule? {
        if let base = reactions["\(metalId)+\(solutionId)"] {
            if let heated = base.heatedOverride?.value, temperature >= (base.heatActivationTemp ?? 60) {
                return heated
            }
            return base
        }

        // Exhaustive Periodic Table & Compound Reactivity Engine (synced with index.html)
        let isNonOxAcid = (solutionId == "HCl" || solutionId == "H2SO4" || solutionId == "CH3COOH" || solutionId == "HF")
        let isAcid = isNonOxAcid || solutionId == "HNO3"
        let isStrongBase = (solutionId == "NaOH" || solutionId == "KOH" || solutionId == "BaOH2")
        let isAqueous = (solutionId != "C2H5OH" && solutionId != "Hg" && solutionId != "Br2")
        let mName = metals[metalId]?.name ?? metalId

        // 0. Alkali Metals (Li, Na, K, Rb, Cs)
        if ["Li", "Na", "K", "Rb", "Cs"].contains(metalId) {
            let spk: Color = (metalId == "K") ? .purple : (metalId == "Li" ? .pink : .orange)
            if solutionId == "C2H5OH" {
                let posDesc = (metalId == "Li") ? "浮在无水乙醇液面（密度小于乙醇）" : "沉在无水乙醇底部（密度大于乙醇）"
                return ReactionRule(reacts: true, equation: "2\(metalId) + 2C₂H₅OH = 2C₂H₅O\(metalId) + H₂↑", phenomenon: "\(mName)\(posDesc)，平稳缓慢冒出氢气气泡，不熔成小球！", productSolutionName: "醇盐溶液", rate: metalId == "K" ? 0.34 : 0.18, soluteRatio: 1.0, h2Ratio: 0.5, productAqFormula: "C₂H₅O\(metalId)", productAqRatio: 1.0, deltaH: -118, bubbleRate: 0.95)
            }
            if solutionId == "Br2" {
                return ReactionRule(reacts: true, equation: "2\(metalId) + Br₂ = 2\(metalId)Br", phenomenon: "\(mName)与液溴剧烈化合放热并伴随火花与红棕溴雾！", productSolutionName: "\(metalId)Br", rate: 1.2, soluteRatio: 0.5, productSolidFormula: "\(metalId)Br", productSolidRatio: 1.0, deltaH: -360, bubbleRate: 1.8, producesSparks: true, sparkColor: spk, gasColor: Color(red: 0.72, green: 0.22, blue: 0.08, opacity: 0.58))
            }
            if solutionId == "FeCl3" {
                return ReactionRule(reacts: true, equation: "6\(metalId) + 6H₂O + 2FeCl₃ = 2Fe(OH)₃↓ + 6\(metalId)Cl + 3H₂↑", phenomenon: "\(mName)浮于液面剧烈冒泡，同时生成大量红褐色 Fe(OH)₃ 沉淀！", productSolutionName: "\(metalId)Cl 溶液", precipitateName: "红褐色氢氧化铁沉淀 (Fe(OH)₃)", rate: 0.65, soluteRatio: 0.33, waterRatio: 1.0, h2Ratio: 0.5, productAqFormula: "\(metalId)Cl", productAqRatio: 1.0, productSolidFormula: "Fe(OH)₃", productSolidRatio: 0.33, deltaH: -220, bubbleRate: 2.2, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: spk, precipitateColor: Color(red: 0.60, green: 0.20, blue: 0.07))
            }
            if solutionId == "CuCl2" || solutionId == "CuSO4" {
                return ReactionRule(reacts: true, equation: "2\(metalId) + 2H₂O + Cu²⁺ = Cu(OH)₂↓ + 2\(metalId)⁺ + H₂↑", phenomenon: "\(mName)先与水剧烈反应，溶液中生成大量蓝色絮状氢氧化铜沉淀！", productSolutionName: "\(metalId) 盐溶液", precipitateName: "蓝色氢氧化铜沉淀 (Cu(OH)₂)", rate: 0.62, soluteRatio: 0.5, waterRatio: 1.0, h2Ratio: 0.5, productAqFormula: "\(metalId)⁺", productAqRatio: 1.0, productSolidFormula: "Cu(OH)₂", productSolidRatio: 0.5, deltaH: -210, bubbleRate: 2.0, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: spk, precipitateColor: Color(red: 0.22, green: 0.74, blue: 0.97), targetLiquidColor: RGBAColor(r: 110, g: 195, b: 250, a: 0.30))
            }
            if solutionId == "HNO3" {
                return ReactionRule(reacts: true, equation: "\(metalId) + 2HNO₃(浓) = \(metalId)NO₃ + NO₂↑ + H₂O", phenomenon: "\(mName)与浓硝酸剧烈反应，火花四溅并涌出红棕色 NO₂ 气体！", productSolutionName: "\(metalId)NO₃ 溶液", rate: 0.85, soluteRatio: 2.0, waterProdRatio: 1.0, no2Ratio: 1.0, productAqFormula: "\(metalId)NO₃", productAqRatio: 1.0, deltaH: -270, bubbleRate: 2.6, dartOnSurface: true, producesSteam: true, producesSparks: true, sparkColor: spk, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.58))
            }
            if isNonOxAcid || isAqueous {
                let explosive = (metalId == "Rb" || metalId == "Cs")
                return ReactionRule(reacts: true, equation: isNonOxAcid ? "2\(metalId) + 2H⁺ = 2\(metalId)⁺ + H₂↑" : "2\(metalId) + 2H₂O = 2\(metalId)OH + H₂↑", phenomenon: explosive ? "\(mName)遇水瞬间剧烈爆炸燃烧，火花四溅并释放大量氢气！" : "\(mName)与溶液剧烈反应，浮于液面游动冒泡并逐渐溶解", productSolutionName: "\(metalId)OH 溶液", rate: explosive ? 1.65 : 0.75, soluteRatio: isNonOxAcid ? 1.0 : 0, waterRatio: isNonOxAcid ? 0 : 1.0, h2Ratio: 0.5, productAqFormula: "\(metalId)OH", productAqRatio: 1.0, deltaH: explosive ? -285 : -205, bubbleRate: explosive ? 3.4 : 2.0, dartOnSurface: true, producesSteam: metalId != "Li", producesSparks: metalId != "Li", sparkColor: spk)
            }
        }

        // 1. Alkaline Earth Metals (Ca, Ba)
        if metalId == "Ca" || metalId == "Ba" {
            if solutionId == "HNO3" {
                return ReactionRule(reacts: true, equation: "\(metalId) + 4HNO₃(浓) = \(metalId)(NO₃)₂ + 2NO₂↑ + 2H₂O", phenomenon: "\(mName)与浓硝酸剧烈反应，涌出大量红棕色 NO₂ 气体！", productSolutionName: "\(metalId)(NO₃)₂", rate: 0.52, soluteRatio: 4.0, waterProdRatio: 2.0, no2Ratio: 2.0, productAqFormula: "\(metalId)(NO₃)₂", productAqRatio: 1.0, deltaH: -560, bubbleRate: 2.2, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.62))
            }
            if isNonOxAcid || isAqueous {
                return ReactionRule(reacts: true, equation: isNonOxAcid ? "\(metalId) + 2H⁺ = \(metalId)²⁺ + H₂↑" : "\(metalId) + 2H₂O = \(metalId)(OH)₂ + H₂↑", phenomenon: "\(mName)沉底剧烈冒泡产生大量氢气并强放热溶解！", productSolutionName: "\(metalId) 溶液", rate: isNonOxAcid ? 0.52 : 0.42, soluteRatio: isNonOxAcid ? 1.0 : 0, waterRatio: isNonOxAcid ? 0 : 2.0, h2Ratio: 1.0, productAqFormula: "\(metalId)²⁺", productAqRatio: 1.0, deltaH: -420, bubbleRate: 2.0, producesSteam: true)
            }
        }

        // 2. Amphoteric Al & Zn with KOH / Ba(OH)2
        if metalId == "Al" && (solutionId == "KOH" || solutionId == "BaOH2") {
            return ReactionRule(reacts: true, equation: "2Al + 2OH⁻ + 2H₂O = 2AlO₂⁻ + 3H₂↑", phenomenon: "两性金属铝与强碱溶液反应产生大量氢气气泡并逐渐溶解", productSolutionName: "偏铝酸盐溶液", rate: 0.24, soluteRatio: 1.0, waterRatio: 1.0, h2Ratio: 1.5, productAqFormula: "AlO₂⁻", productAqRatio: 1.0, deltaH: -415, bubbleRate: 1.45)
        }
        if metalId == "Zn" && (solutionId == "KOH" || solutionId == "BaOH2") && temperature >= 55 {
            return ReactionRule(reacts: true, equation: "Zn + 2OH⁻ =(△) ZnO₂²⁻ + H₂↑", phenomenon: "加热下锌与强碱反应产生氢气气泡并溶解", productSolutionName: "锌酸盐溶液", rate: 0.16, soluteRatio: 2.0, h2Ratio: 1.0, productAqFormula: "ZnO₂²⁻", productAqRatio: 1.0, deltaH: -95, bubbleRate: 1.0)
        }

        // 3. Activity Series (Mg, Al, Zn, Fe, Cu, Ag)
        let ranks: [String: Double] = ["Mg": 10, "Al": 9, "Zn": 7, "Fe": 5, "Cu": 1, "Ag": 0.2]
        if let rank = ranks[metalId] {
            if isNonOxAcid && rank >= 3 {
                let weakMul = (solutionId == "CH3COOH") ? 0.45 : 1.0
                return ReactionRule(reacts: true, equation: "\(metalId) + 2H⁺ = \(metalId)²⁺ + H₂↑", phenomenon: "\(mName)与酸发生置换反应，表面持续冒出氢气气泡并逐渐溶解", productSolutionName: "\(metalId) 盐溶液", rate: 0.20 * weakMul, soluteRatio: 1.0, h2Ratio: 1.0, productAqFormula: "\(metalId)²⁺", productAqRatio: 1.0, deltaH: -190, bubbleRate: 1.1 * weakMul)
            }
            if (solutionId == "CuCl2" || solutionId == "CuSO4") && rank > 1 {
                return ReactionRule(reacts: true, equation: "\(metalId) + Cu²⁺ = \(metalId)²⁺ + Cu", phenomenon: "\(mName)表面析出紫红色金属铜，溶液蓝/蓝绿色逐渐变浅", productSolutionName: "\(metalId) 盐溶液", precipitateName: "置换出的金属铜 (Cu)", rate: 0.16, soluteRatio: 1.0, productAqFormula: "\(metalId)²⁺", productAqRatio: 1.0, productSolidFormula: "Cu", productSolidRatio: 1.0, deltaH: -210, coatingColor: Color(red: 0.85, green: 0.47, blue: 0.27), precipitateColor: Color(red: 0.76, green: 0.35, blue: 0.17), targetLiquidColor: metalId == "Fe" ? RGBAColor(r: 84, g: 218, b: 148, a: 0.46) : RGBAColor(r: 185, g: 220, b: 248, a: 0.28))
            }
            if solutionId == "PbNO32" && rank > 3 {
                return ReactionRule(reacts: true, equation: "\(metalId) + Pb²⁺ = \(metalId)²⁺ + Pb", phenomenon: "铅树置换：\(mName)表面析出深灰色闪亮金属铅晶体！", productSolutionName: "\(metalId) 硝酸盐", precipitateName: "置换出的金属铅 (Pb)", rate: 0.16, soluteRatio: 1.0, productAqFormula: "\(metalId)²⁺", productAqRatio: 1.0, productSolidFormula: "Pb", productSolidRatio: 1.0, deltaH: -155, coatingColor: .gray, precipitateColor: .gray)
            }
            if solutionId == "FeSO4" && rank > 5 {
                return ReactionRule(reacts: true, equation: "\(metalId) + FeSO₄ = \(metalId)SO₄ + Fe", phenomenon: "\(mName)置换出灰黑色金属铁粉，浅绿色溶液逐渐褪为无色！", productSolutionName: "\(metalId)SO₄", precipitateName: "置换出的金属铁 (Fe)", rate: 0.16, soluteRatio: 1.0, productAqFormula: "\(metalId)SO₄", productAqRatio: 1.0, productSolidFormula: "Fe", productSolidRatio: 1.0, deltaH: -180, coatingColor: .gray, precipitateColor: .black, targetLiquidColor: RGBAColor(r: 195, g: 224, b: 248, a: 0.26))
            }
            if solutionId == "FeCl3" && rank >= 1 {
                return ReactionRule(reacts: true, equation: "\(metalId) + 2Fe³⁺ = \(metalId)²⁺ + 2Fe²⁺", phenomenon: "\(mName)还原三价铁，棕黄色氯化铁溶液逐渐变为浅绿色！", productSolutionName: "亚铁盐混合液", rate: 0.18, soluteRatio: 2.0, productAqFormula: "FeCl₂", productAqRatio: 2.0, deltaH: -220, targetLiquidColor: RGBAColor(r: 90, g: 224, b: 152, a: 0.46))
            }
            if solutionId == "Br2" && rank >= 1 {
                return ReactionRule(reacts: true, equation: "\(metalId) + Br₂ = \(metalId)Br₂", phenomenon: "\(mName)与深红棕色液溴发生氧化还原反应，溴色逐渐变浅！", productSolutionName: "\(metalId)Br₂", rate: 0.25, soluteRatio: 1.0, productAqFormula: "\(metalId)Br₂", productAqRatio: 1.0, deltaH: -260, bubbleRate: 0.4, targetLiquidColor: RGBAColor(r: 185, g: 220, b: 245, a: 0.34))
            }
        }

        // 4. Noble Metals (Au/Pt dissolve in Aqua Regia = HCl + HNO3!) & Nonmetals
        if (metalId == "Au" || metalId == "Pt") && hasAquaRegia && (solutionId == "HNO3" || solutionId == "HCl") {
            let isAu = metalId == "Au"
            return ReactionRule(reacts: true, equation: isAu ? "Au + HNO₃ + 4HCl = HAuCl₄ + NO↑ + 2H₂O" : "Pt + 4HNO₃ + 6HCl = H₂PtCl₆ + 4NO₂↑ + 4H₂O", phenomenon: "王水溶解贵金属！盐酸与浓硝酸混合后将\(mName)缓慢溶解，溶液呈金黄色！", productSolutionName: isAu ? "氯金酸溶液 (HAuCl₄)" : "氯铂酸溶液", rate: 0.14, soluteRatio: 1.5, waterProdRatio: 2.0, no2Ratio: 1.0, productAqFormula: isAu ? "HAuCl₄" : "H₂PtCl₆", productAqRatio: 1.0, deltaH: -140, bubbleRate: 1.1, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.55), targetLiquidColor: RGBAColor(r: 245, g: 196, b: 42, a: 0.56))
        }
        if (metalId == "Au" || metalId == "Pt") && isAcid {
            return ReactionRule(reacts: false, equation: "\(metalId) 性质极稳定，不溶于单一酸", phenomenon: "\(mName)为贵金属，不溶于单一酸（同时加入盐酸与浓硝酸配成「王水」可溶解）")
        }
        if metalId == "Si" && (isStrongBase || solutionId == "HF") {
            return ReactionRule(reacts: true, equation: solutionId == "HF" ? "Si + 4HF = SiF₄↑ + 2H₂↑" : "Si + 2OH⁻ + H₂O = SiO₃²⁻ + 2H₂↑", phenomenon: "晶体硅与强碱/氢氟酸反应，产生大量氢气气泡并逐渐溶解！", productSolutionName: "硅酸盐溶液", rate: 0.22, soluteRatio: 2.0, h2Ratio: 2.0, productAqFormula: "Na₂SiO₃", productAqRatio: 1.0, deltaH: -320, bubbleRate: 1.5)
        }
        if metalId == "I2" {
            if solutionId == "C2H5OH" { return ReactionRule(reacts: true, equation: "I₂(s) =(C₂H₅OH) I₂(乙醇溶液)", phenomenon: "紫黑色碘晶体溶于乙醇，形成棕红色医用碘酒！", productSolutionName: "碘酒", rate: 0.38, soluteRatio: 0, productAqFormula: "I₂(碘酒)", productAqRatio: 1.0, deltaH: 0, targetLiquidColor: RGBAColor(r: 146, g: 52, b: 18, a: 0.80)) }
            if solutionId == "KI" { return ReactionRule(reacts: true, equation: "I₂ + I⁻ ⇌ I₃⁻", phenomenon: "单质碘在碘化钾溶液中形成配离子迅速溶解，溶液呈深棕黄色！", productSolutionName: "KI₃", rate: 0.42, soluteRatio: 0.5, productAqFormula: "KI₃", productAqRatio: 1.0, deltaH: 0, targetLiquidColor: RGBAColor(r: 168, g: 76, b: 16, a: 0.78)) }
            if isStrongBase { return ReactionRule(reacts: true, equation: "I₂ + 2OH⁻ = I⁻ + IO⁻ + H₂O", phenomenon: "紫黑色碘与强碱发生歧化反应溶解，溶液变无色透明！", productSolutionName: "碘化物溶液", rate: 0.34, soluteRatio: 2.0, productAqFormula: "NaI", productAqRatio: 1.0, deltaH: -35, targetLiquidColor: RGBAColor(r: 200, g: 224, b: 248, a: 0.25)) }
            if solutionId == "Na2S" { return ReactionRule(reacts: true, equation: "I₂ + S²⁻ = 2I⁻ + S↓", phenomenon: "单质碘氧化硫离子，析出淡黄色硫单质沉淀！", productSolutionName: "碘化物溶液", precipitateName: "淡黄色硫粉 (S)", rate: 0.36, soluteRatio: 1.0, productSolidFormula: "S", productSolidRatio: 1.0, deltaH: -48, precipitateColor: .yellow) }
        }
        if (metalId == "C" || metalId == "S") && solutionId == "HNO3" && temperature >= 75 {
            return ReactionRule(reacts: true, equation: metalId == "C" ? "C + 4HNO₃(浓) =(△) CO₂↑ + 4NO₂↑ + 2H₂O" : "S + 6HNO₃(浓) =(△) H₂SO₄ + 6NO₂↑ + 2H₂O", phenomenon: "加热下\(mName)被浓硝酸氧化，涌出大量红棕色 NO₂ 气体！", productSolutionName: "硝酸氧化液", rate: 0.22, soluteRatio: 4.0, waterProdRatio: 2.0, co2Ratio: metalId == "C" ? 1.0 : 0, no2Ratio: 4.0, deltaH: -100, bubbleRate: 1.5, gasColor: Color(red: 0.86, green: 0.36, blue: 0.13, opacity: 0.62))
        }

        // 5. Compound Solids Universal Reactivity
        if metalId == "CaCO3" && isAcid {
            if solutionId == "H2SO4" {
                return ReactionRule(reacts: true, equation: "CaCO₃ + H₂SO₄ = CaSO₄ + H₂O + CO₂↑", phenomenon: "生成微溶硫酸钙覆盖大理石表面，气泡逐渐变慢（故实验室不用稀硫酸制 CO₂）", productSolutionName: "硫酸钙悬浊液", precipitateName: "微溶硫酸钙 (CaSO₄)", rate: 0.045, soluteRatio: 1.0, waterProdRatio: 1.0, co2Ratio: 1.0, productSolidFormula: "CaSO₄", productSolidRatio: 1.0, deltaH: -15, bubbleRate: 0.45, precipitateColor: .white)
            }
            return ReactionRule(reacts: true, equation: "CaCO₃ + 2H⁺ = Ca²⁺ + H₂O + CO₂↑", phenomenon: "碳酸钙遇酸持续冒泡溶解，产生大量二氧化碳气体！", productSolutionName: "钙盐溶液", rate: solutionId == "CH3COOH" ? 0.16 : 0.30, soluteRatio: 1.0, waterProdRatio: 1.0, co2Ratio: 1.0, productAqFormula: "Ca²⁺", productAqRatio: 1.0, deltaH: -16, bubbleRate: 1.6)
        }
        if metalId == "NaHCO3" && isAcid {
            return ReactionRule(reacts: true, equation: "HCO₃⁻ + H⁺ = H₂O + CO₂↑", phenomenon: "小苏打遇酸瞬间剧烈冒泡，放出大量二氧化碳气体并迅速溶解！", productSolutionName: "钠盐溶液", rate: 0.65, soluteRatio: 1.0, waterProdRatio: 1.0, co2Ratio: 1.0, productAqFormula: "Na⁺", productAqRatio: 1.0, deltaH: -14, bubbleRate: 2.5)
        }
        if metalId == "CaO" && isAcid {
            return ReactionRule(reacts: true, equation: "CaO + 2H⁺ = Ca²⁺ + H₂O", phenomenon: "生石灰与酸剧烈中和放热并迅速溶解！", productSolutionName: "钙盐溶液", rate: 0.36, soluteRatio: 1.0, waterProdRatio: 1.0, productAqFormula: "Ca²⁺", productAqRatio: 1.0, deltaH: -194, producesSteam: true)
        }
        if metalId == "CuO" && isAcid {
            return ReactionRule(reacts: true, equation: "CuO + 2H⁺ = Cu²⁺ + H₂O", phenomenon: "黑色氧化铜溶于酸，溶液变为清澈的天蓝色铜盐溶液！", productSolutionName: "铜盐溶液", rate: 0.10, soluteRatio: 1.0, waterProdRatio: 1.0, productAqFormula: "Cu²⁺", productAqRatio: 1.0, deltaH: -64, targetLiquidColor: RGBAColor(r: 32, g: 160, b: 255, a: 0.56))
        }
        if metalId == "Fe2O3" && isAcid {
            return ReactionRule(reacts: true, equation: "Fe₂O₃ + 6H⁺ = 2Fe³⁺ + 3H₂O", phenomenon: "红棕色铁锈溶于酸，溶液渐变为棕黄色三价铁溶液！", productSolutionName: "铁盐溶液", rate: 0.08, soluteRatio: 2.0, waterProdRatio: 3.0, productAqFormula: "Fe³⁺", productAqRatio: 2.0, deltaH: -96, targetLiquidColor: RGBAColor(r: 218, g: 148, b: 28, a: 0.58))
        }
        if metalId == "Na2O2" && (isAcid || isAqueous) {
            return ReactionRule(reacts: true, equation: isAcid ? "2Na₂O₂ + 4H⁺ = 4Na⁺ + 2H₂O + O₂↑" : "2Na₂O₂ + 2H₂O = 4NaOH + O₂↑", phenomenon: "淡黄色过氧化钠剧烈反应放出大量氧气并强放热！", productSolutionName: "钠盐/碱溶液", rate: 0.72, soluteRatio: isAcid ? 1.5 : 0, waterRatio: isAcid ? 0 : 1.0, o2Ratio: 0.5, productAqFormula: "NaOH", productAqRatio: 2.0, deltaH: -195, bubbleRate: 2.6, producesSteam: true)
        }
        if metalId == "MnO2" && solutionId == "HCl" && temperature >= 65 {
            return ReactionRule(reacts: true, equation: "MnO₂ + 4HCl(浓) =(△) MnCl₂ + Cl₂↑ + 2H₂O", phenomenon: "实验室制氯气！加热下二氧化锰氧化盐酸，涌出黄绿色刺激性 Cl₂ 气体！", productSolutionName: "氯化锰溶液", rate: 0.24, soluteRatio: 4.0, waterProdRatio: 2.0, productAqFormula: "MnCl₂", productAqRatio: 1.0, deltaH: -35, bubbleRate: 1.6, gasColor: Color(red: 0.52, green: 0.80, blue: 0.09, opacity: 0.56))
        }
        if metalId == "CaC2" && isAqueous {
            return ReactionRule(reacts: true, equation: "CaC₂ + 2H₂O = Ca(OH)₂ + C₂H₂↑", phenomenon: "电石遇水剧烈反应放出大量可燃乙炔气体 (C₂H₂)！", productSolutionName: "氢氧化钙悬浊液", rate: 0.65, soluteRatio: 0, waterRatio: 2.0, productSolidFormula: "Ca(OH)₂", productSolidRatio: 1.0, deltaH: -128, bubbleRate: 2.4, producesSteam: true, precipitateColor: .white)
        }
        if metalId == "FeS" && isAcid {
            return ReactionRule(reacts: true, equation: "FeS + 2H⁺ = Fe²⁺ + H₂S↑", phenomenon: "硫化亚铁与酸反应，产生臭鸡蛋气味的硫化氢气体 (H₂S)！", productSolutionName: "亚铁盐溶液", rate: 0.36, soluteRatio: 1.0, productAqFormula: "FeCl₂", productAqRatio: 1.0, deltaH: -22, bubbleRate: 1.8, targetLiquidColor: RGBAColor(r: 110, g: 214, b: 156, a: 0.42))
        }
        if metalId == "NaOH_s" && (solutionId == "H2O" || isAcid) {
            if isAcid { return ReactionRule(reacts: true, equation: "NaOH + H⁺ = Na⁺ + H₂O", phenomenon: "固体烧碱与酸剧烈中和，放出大量热量！", productSolutionName: "钠盐溶液", rate: 0.65, soluteRatio: 1.0, waterProdRatio: 1.0, productAqFormula: "Na⁺", productAqRatio: 1.0, deltaH: -110, producesSteam: true) }
            return ReactionRule(reacts: true, equation: "NaOH =(H₂O) Na⁺ + OH⁻", phenomenon: "固体烧碱迅速溶解放出大量热量，烧杯明显升温！", productSolutionName: "NaOH 溶液", rate: 0.60, soluteRatio: 0, productAqFormula: "NaOH", productAqRatio: 1.0, deltaH: -210, producesSteam: true)
        }
        if metalId == "NH4NO3" && solutionId == "H2O" {
            return ReactionRule(reacts: true, equation: "NH₄NO₃ =(H₂O) NH₄⁺ + NO₃⁻", phenomenon: "硝酸铵溶于水电离并剧烈吸热，烧杯温度明显下降！", productSolutionName: "硝酸铵溶液", rate: 0.55, soluteRatio: 0, productAqFormula: "NH₄NO₃", productAqRatio: 1.0, deltaH: 260)
        }
        if metalId == "CuSO4_5H2O" && solutionId == "H2O" {
            return ReactionRule(reacts: true, equation: "CuSO₄·5H₂O =(H₂O) Cu²⁺ + SO₄²⁻ + 5H₂O", phenomenon: "蓝色胆矾晶体溶于水，形成清澈的天蓝色硫酸铜溶液", productSolutionName: "硫酸铜溶液", rate: 0.36, soluteRatio: 0, productAqFormula: "CuSO₄", productAqRatio: 1.0, deltaH: 12, targetLiquidColor: RGBAColor(r: 32, g: 160, b: 255, a: 0.56))
        }
        if metalId == "P2O5" && isAqueous {
            return ReactionRule(reacts: true, equation: "P₂O₅ + 3H₂O = 2H₃PO₄", phenomenon: "五氧化二磷遇水剧烈放热生成磷酸，伴有白雾升腾！", productSolutionName: "磷酸溶液", rate: 0.62, soluteRatio: 0, waterRatio: 3.0, productAqFormula: "H₃PO₄", productAqRatio: 2.0, deltaH: -230, bubbleRate: 0.8, producesSteam: true)
        }
        if metalId == "SiO2" && solutionId == "HF" {
            return ReactionRule(reacts: true, equation: "SiO₂ + 4HF = SiF₄↑ + 2H₂O", phenomenon: "二氧化硅被氢氟酸腐蚀溶解，产生四氟化硅气泡！", productSolutionName: "氟硅酸溶液", rate: 0.32, soluteRatio: 2.0, productAqFormula: "H₂SiF₆", productAqRatio: 1.0, deltaH: -95, bubbleRate: 1.3)
        }
        return nil
    }

    // MARK: - 28 Classic China Junior & Senior High School Experiments (Step-by-Step)
    static let classicExperiments: [ClassicExperimentPreset] = [
        ClassicExperimentPreset(id: "flame_test_lab", icon: "🌈", title: "焰色反应（自由选元素）", tag: "Li / Na / K / Ca / Sr / Ba / Cu…", subtitle: "自选 12 种元素铂丝灼烧，支持稀盐酸洗净与蓝色钴玻璃观察", steps: []),
        ClassicExperimentPreset(id: "h2_boom", icon: "💥", title: "氢气爆炸实验", tag: "Zn + HCl → 点燃 H₂", subtitle: "产气集满爆炸极限，自动划火柴引爆", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入稀盐酸 (HCl)", action: .addSolution("HCl")),
            ExperimentStep(delaySeconds: 1.1, message: "步骤 2/3：投入金属锌粒 (Zn) 制取 H₂", action: .addSolid("Zn")),
            ExperimentStep(delaySeconds: 3.6, message: "步骤 3/3：H₂ 已达爆炸极限，划火柴引爆！", action: .lightMatch)
        ]),
        ClassicExperimentPreset(id: "na_water", icon: "🌊", title: "钠遇水：浮熔游响红", tag: "Na + H₂O + 酚酞", subtitle: "课本五字经典现象：浮、熔、游、响、红", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入蒸馏水 (H₂O)", action: .addSolution("H2O")),
            ExperimentStep(delaySeconds: 1.0, message: "步骤 2/3：滴入酚酞指示剂", action: .addSolution("Phenol")),
            ExperimentStep(delaySeconds: 1.8, message: "步骤 3/3：投入金属钠粒 (Na)", action: .addSolid("Na"))
        ]),
        ClassicExperimentPreset(id: "k_water", icon: "🔥", title: "钾遇水紫焰 + 酚酞", tag: "K + H₂O + 酚酞", subtitle: "浮面紫红火花剧烈燃烧，溶液瞬间变玫红", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入蒸馏水 (H₂O)", action: .addSolution("H2O")),
            ExperimentStep(delaySeconds: 1.05, message: "步骤 2/3：滴入酚酞指示剂", action: .addSolution("Phenol")),
            ExperimentStep(delaySeconds: 1.85, message: "步骤 3/3：投入金属钾粒 (K)", action: .addSolid("K"))
        ]),
        ClassicExperimentPreset(id: "na_cuso4", icon: "💙", title: "钠与硫酸铜(高频易错)", tag: "Na + CuSO₄", subtitle: "不置换出铜！先与水反应并生成蓝色 Cu(OH)₂↓", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入蓝色硫酸铜溶液 (CuSO₄)", action: .addSolution("CuSO4")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属钠粒 (Na)", action: .addSolid("Na"))
        ]),
        ClassicExperimentPreset(id: "mg_burn", icon: "✨", title: "镁在空气中燃烧", tag: "2Mg + O₂ =(点燃) 2MgO", subtitle: "划火柴点燃镁粒，发出耀眼白光生成 MgO", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：投入干燥金属镁粒 (Mg)", action: .addSolid("Mg")),
            ExperimentStep(delaySeconds: 1.4, message: "步骤 2/2：划燃火柴点燃镁粒！", action: .igniteFirstPellet)
        ]),
        ClassicExperimentPreset(id: "na_burn", icon: "🌟", title: "钠在空气中燃烧", tag: "2Na + O₂ =(点燃) Na₂O₂", subtitle: "划火柴点燃钠粒，发出明亮黄色火焰", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：投入干燥金属钠粒 (Na)", action: .addSolid("Na")),
            ExperimentStep(delaySeconds: 1.4, message: "步骤 2/2：划燃火柴点燃钠粒！", action: .igniteFirstPellet)
        ]),
        ClassicExperimentPreset(id: "fe_cuso4", icon: "🧪", title: "湿法炼铜", tag: "Fe + CuSO₄", subtitle: "铁粒溶解、析出紫红铜，蓝液渐变浅绿", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入蓝色硫酸铜溶液 (CuSO₄)", action: .addSolution("CuSO4")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铁粒 (Fe)", action: .addSolid("Fe"))
        ]),
        ClassicExperimentPreset(id: "cu_agno3", icon: "🪙", title: "铜置换银树", tag: "Cu + AgNO₃", subtitle: "铜粒表面析出闪亮金属银，溶液变天蓝", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入硝酸银溶液 (AgNO₃)", action: .addSolution("AgNO3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铜粒 (Cu)", action: .addSolid("Cu"))
        ]),
        ClassicExperimentPreset(id: "al_naoh", icon: "⚗️", title: "两性金属铝溶强碱", tag: "Al + NaOH + H₂O", subtitle: "铝与氢氧化钠剧烈反应放出大量 H₂", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入氢氧化钠溶液 (NaOH)", action: .addSolution("NaOH")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铝粒 (Al)", action: .addSolid("Al"))
        ]),
        ClassicExperimentPreset(id: "o2_cat", icon: "🫧", title: "实验室制氧气", tag: "H₂O₂ + MnO₂", subtitle: "黑色二氧化锰催化双氧水剧烈放氧", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入过氧化氢溶液 (H₂O₂)", action: .addSolution("H2O2")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：加入二氧化锰催化剂 (MnO₂)", action: .addSolid("MnO2"))
        ]),
        ClassicExperimentPreset(id: "co2_lab", icon: "🌫️", title: "实验室制二氧化碳", tag: "CaCO₃ + HCl", subtitle: "大理石与稀盐酸剧烈反应产生大量 CO₂", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀盐酸 (HCl)", action: .addSolution("HCl")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入碳酸钙大理石 (CaCO₃)", action: .addSolid("CaCO3"))
        ]),
        ClassicExperimentPreset(id: "nahco3_hcl", icon: "🧯", title: "泡沫灭火器原理", tag: "NaHCO₃ + HCl", subtitle: "小苏打遇稀盐酸瞬间喷涌大量 CO₂ 气泡", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀盐酸 (HCl)", action: .addSolution("HCl")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入碳酸氢钠小苏打 (NaHCO₃)", action: .addSolid("NaHCO3"))
        ]),
        ClassicExperimentPreset(id: "cu_hno3", icon: "☁️", title: "浓硝酸氧化铜", tag: "Cu + HNO₃(浓)", subtitle: "剧烈涌出红棕色 NO₂ 烟雾，溶液变蓝绿", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入浓硝酸 (HNO₃)", action: .addSolution("HNO3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铜粒 (Cu)", action: .addSolid("Cu"))
        ]),
        ClassicExperimentPreset(id: "al_passivate", icon: "🌡️", title: "加热解除铝钝化", tag: "Al + 浓HNO₃ + 加热", subtitle: "常温钝化不反应，滑出加热丝升温即爆发", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入浓硝酸 (HNO₃)", action: .addSolution("HNO3")),
            ExperimentStep(delaySeconds: 1.1, message: "步骤 2/3：投入铝粒 (Al) — 常温钝化", action: .addSolid("Al")),
            ExperimentStep(delaySeconds: 2.5, message: "步骤 3/3：滑出底部加热丝升温解除钝化！", action: .turnOnHeater)
        ]),
        ClassicExperimentPreset(id: "fe_passivate", icon: "♨️", title: "加热解除铁钝化", tag: "Fe + 浓HNO₃ + 加热", subtitle: "常温钝化，加热后爆发红棕 NO₂ 且变棕黄", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入浓硝酸 (HNO₃)", action: .addSolution("HNO3")),
            ExperimentStep(delaySeconds: 1.1, message: "步骤 2/3：投入铁粒 (Fe) — 常温钝化", action: .addSolid("Fe")),
            ExperimentStep(delaySeconds: 2.5, message: "步骤 3/3：滑出底部加热丝升温解除钝化！", action: .turnOnHeater)
        ]),
        ClassicExperimentPreset(id: "mg_hot_h2o", icon: "💧", title: "镁与热水反应", tag: "Mg + H₂O + 加热", subtitle: "冷水反应极慢，底部加热后气泡明显加速", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入蒸馏水 (H₂O)", action: .addSolution("H2O")),
            ExperimentStep(delaySeconds: 1.1, message: "步骤 2/3：投入金属镁粒 (Mg) — 常温极慢", action: .addSolid("Mg")),
            ExperimentStep(delaySeconds: 2.4, message: "步骤 3/3：滑出加热丝升温，观察产气加快！", action: .turnOnHeater)
        ]),
        ClassicExperimentPreset(id: "fe3_kscn", icon: "🩸", title: "Fe³⁺ 血红离子检验", tag: "FeCl₃ + KSCN", subtitle: "棕黄氯化铁遇硫氰化钾瞬间变深血红", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入氯化铁溶液 (FeCl₃)", action: .addSolution("FeCl3")),
            ExperimentStep(delaySeconds: 1.2, message: "步骤 2/2：倒入硫氰化钾溶液 (KSCN)", action: .addSolution("KSCN"))
        ]),
        ClassicExperimentPreset(id: "feoh3_ppt", icon: "🤎", title: "红褐色氢氧化铁沉淀", tag: "FeCl₃ + NaOH", subtitle: "生成大量红褐色絮状 Fe(OH)₃ 沉淀", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入氯化铁溶液 (FeCl₃)", action: .addSolution("FeCl3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：倒入氢氧化钠溶液 (NaOH)", action: .addSolution("NaOH"))
        ]),
        ClassicExperimentPreset(id: "so4_test", icon: "⚪", title: "SO₄²⁻ 硫酸根检验", tag: "H₂SO₄ + BaCl₂", subtitle: "立刻生成不溶于酸的白色 BaSO₄↓ 沉淀", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀硫酸 (H₂SO₄)", action: .addSolution("H2SO4")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：倒入氯化钡溶液 (BaCl₂)", action: .addSolution("BaCl2"))
        ]),
        ClassicExperimentPreset(id: "cl_test", icon: "🤍", title: "Cl⁻ 氯离子检验", tag: "HCl + AgNO₃", subtitle: "立刻生成白色凝乳状 AgCl↓ 沉淀", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀盐酸 (HCl)", action: .addSolution("HCl")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：倒入硝酸银溶液 (AgNO₃)", action: .addSolution("AgNO3"))
        ]),
        ClassicExperimentPreset(id: "neutralize", icon: "🎀", title: "酸碱中和滴定褪色", tag: "NaOH + 酚酞 + HCl", subtitle: "碱液使酚酞变玫红，加酸中和放热并褪色", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入氢氧化钠溶液 (NaOH)", action: .addSolution("NaOH")),
            ExperimentStep(delaySeconds: 1.1, message: "步骤 2/3：滴入酚酞 — 瞬间变玫红色！", action: .addSolution("Phenol")),
            ExperimentStep(delaySeconds: 2.4, message: "步骤 3/3：倒入稀盐酸中和放热并褪色！", action: .addSolution("HCl"))
        ]),
        ClassicExperimentPreset(id: "fe2o3_hcl", icon: "🦀", title: "稀盐酸除铁锈", tag: "Fe₂O₃ + HCl", subtitle: "红棕铁锈逐渐溶解，溶液变为棕黄色 FeCl₃", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀盐酸 (HCl)", action: .addSolution("HCl")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入红棕色氧化铁铁锈 (Fe₂O₃)", action: .addSolid("Fe2O3"))
        ]),
        ClassicExperimentPreset(id: "cuo_h2so4", icon: "💎", title: "氧化铜溶于稀硫酸", tag: "CuO + H₂SO₄", subtitle: "黑色氧化铜溶解，无色酸液变天蓝 CuSO₄", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入稀硫酸 (H₂SO₄)", action: .addSolution("H2SO4")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入黑色氧化铜粉末 (CuO)", action: .addSolid("CuO"))
        ]),
        ClassicExperimentPreset(id: "fe3_to_fe2", icon: "🟢", title: "Fe³⁺ 归中变 Fe²⁺", tag: "FeCl₃ + Fe", subtitle: "棕黄氯化铁与铁粒归中反应变为浅绿色", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入氯化铁溶液 (FeCl₃)", action: .addSolution("FeCl3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铁粒 (Fe)", action: .addSolid("Fe"))
        ]),
        ClassicExperimentPreset(id: "pcb_etch", icon: "🔌", title: "印刷电路板刻蚀", tag: "FeCl₃ + Cu", subtitle: "棕黄氯化铁溶解铜粒，溶液变为蓝绿色", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入氯化铁溶液 (FeCl₃)", action: .addSolution("FeCl3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入金属铜粒 (Cu)", action: .addSolid("Cu"))
        ]),
        ClassicExperimentPreset(id: "cao_boil", icon: "♨️", title: "生石灰遇水强放热", tag: "CaO + H₂O + 酚酞", subtitle: "绝热放热升温冒白雾，生成碱性浑浊液", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/3：倒入蒸馏水 (H₂O)", action: .addSolution("H2O")),
            ExperimentStep(delaySeconds: 1.0, message: "步骤 2/3：滴入酚酞指示剂", action: .addSolution("Phenol")),
            ExperimentStep(delaySeconds: 1.75, message: "步骤 3/3：投入氧化钙生石灰 (CaO)", action: .addSolid("CaO"))
        ]),
        ClassicExperimentPreset(id: "na2o2_o2", icon: "💛", title: "过氧化钠供氧实验", tag: "Na₂O₂ + H₂O", subtitle: "呼吸面具供氧原理：放大量 O₂ 并强放热", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入蒸馏水 (H₂O)", action: .addSolution("H2O")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：投入淡黄色过氧化钠 (Na₂O₂)", action: .addSolid("Na2O2"))
        ]),
        ClassicExperimentPreset(id: "caustic_soda", icon: "🏭", title: "工业苛化法制烧碱", tag: "Na₂CO₃ + Ca(OH)₂", subtitle: "纯碱与澄清石灰水反应生成白色 CaCO₃↓", steps: [
            ExperimentStep(delaySeconds: 0.25, message: "步骤 1/2：倒入碳酸钠溶液 (Na₂CO₃)", action: .addSolution("Na2CO3")),
            ExperimentStep(delaySeconds: 1.15, message: "步骤 2/2：倒入澄清石灰水 (Ca(OH)₂)", action: .addSolution("CaOH2"))
        ])
    ]
}
