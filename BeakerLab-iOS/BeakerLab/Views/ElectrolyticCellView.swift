import SwiftUI

/// Free Electrolytic Cell Lab (Swipe Left from Beaker) — Full-screen black electrolytic tank.
/// Supports customizable electrolytes, inert vs. active anodes, cathode materials, DC voltage,
/// phenolphthalein indicator, electron flow animation, ion migration, plating & dissolution.
struct ElectrolyticCellView: View {
    @Binding var selectedPage: Int

    @State private var powerOn = false
    @State private var voltage: Double = 6.0
    @State private var electrolyte = "CuCl2" // CuCl2, CuSO4, NaCl, H2SO4, AgNO3
    @State private var anode = "C"           // C, Cu, Fe, Ag
    @State private var cathode = "C"         // C, Fe, Cu
    @State private var phenolAdded = false

    @State private var anodeWear: Double = 0
    @State private var cathodePlate: Double = 0
    @State private var alkaliCloud: Double = 0
    @State private var solFade: Double = 0
    @State private var chargeC: Double = 0
    @State private var electronMol: Double = 0
    @State private var simTime: Double = 0
    @State private var lastDate: Date? = nil
    @State private var bubbles: [(x: CGFloat, y: CGFloat, vy: CGFloat, r: CGFloat, color: Color)] = []

    private let electrolytes: [(id: String, label: String)] = [
        ("CuCl2", "CuCl₂"), ("CuSO4", "CuSO₄"), ("NaCl", "饱和NaCl"), ("H2SO4", "稀H₂SO₄"), ("AgNO3", "AgNO₃")
    ]
    private let anodes: [(id: String, label: String)] = [
        ("C", "石墨 C"), ("Cu", "活性 Cu"), ("Fe", "活性 Fe"), ("Ag", "活性 Ag")
    ]
    private let cathodes: [(id: String, label: String)] = [
        ("C", "石墨 C"), ("Fe", "铁棒 Fe"), ("Cu", "铜棒 Cu")
    ]

    private struct ElectroRule {
        let anodeEq: String
        let cathodeEq: String
        let totalEq: String
        let anodeGasColor: Color?
        let cathodeGasColor: Color?
        let plateColor: Color?
        let makesCathodeOH: Bool
        let anodeDissolves: Bool
        let fadesBlue: Bool
    }

    private var currentRule: ElectroRule {
        let anodeEq: String
        var anodeGas: Color? = nil
        let anodeDissolves = (anode != "C")
        if anode == "Cu" { anodeEq = "Cu - 2e⁻ = Cu²⁺（活性阳极溶解）" }
        else if anode == "Fe" { anodeEq = "Fe - 2e⁻ = Fe²⁺（活性阳极溶解）" }
        else if anode == "Ag" { anodeEq = "Ag - e⁻ = Ag⁺（活性阳极溶解）" }
        else if electrolyte == "CuCl2" || electrolyte == "NaCl" {
            anodeEq = "2Cl⁻ - 2e⁻ = Cl₂↑（黄绿色气体）"
            anodeGas = Color(red: 0.75, green: 0.95, blue: 0.39, opacity: 0.8)
        } else {
            anodeEq = "2H₂O - 4e⁻ = O₂↑ + 4H⁺"
            anodeGas = .white.opacity(0.82)
        }

        let cathodeEq: String
        var cathodeGas: Color? = nil
        var plateColor: Color? = nil
        var makesOH = false
        var fadesBlue = false

        if electrolyte == "AgNO3" || anode == "Ag" {
            cathodeEq = "Ag⁺ + e⁻ = Ag（析出银白镀层）"
            plateColor = .white
        } else if electrolyte == "CuCl2" || electrolyte == "CuSO4" || anode == "Cu" {
            cathodeEq = "Cu²⁺ + 2e⁻ = Cu（析出紫红铜层）"
            plateColor = Color(red: 0.85, green: 0.47, blue: 0.27)
            if anode == "C" { fadesBlue = true }
        } else {
            cathodeEq = "2H₂O + 2e⁻ = H₂↑ + 2OH⁻"
            cathodeGas = Color.cyan.opacity(0.85)
            makesOH = (electrolyte == "NaCl")
        }

        let totalEq: String
        if anode == "Cu" && (electrolyte == "CuSO4" || electrolyte == "CuCl2") {
            totalEq = "精炼铜 / 电镀铜：阳极 Cu 溶解，阴极析出 Cu"
        } else if anode == "Ag" && electrolyte == "AgNO3" {
            totalEq = "电镀银：阳极 Ag 溶解，阴极均匀镀上亮银"
        } else if anode == "C" && electrolyte == "CuCl2" {
            totalEq = "CuCl₂ =(电解) Cu + Cl₂↑"
        } else if anode == "C" && electrolyte == "CuSO4" {
            totalEq = "2CuSO₄ + 2H₂O =(电解) 2Cu + O₂↑ + 2H₂SO₄"
        } else if anode == "C" && electrolyte == "NaCl" {
            totalEq = "2NaCl + 2H₂O =(电解) 2NaOH + H₂↑ + Cl₂↑"
        } else if anode == "C" && electrolyte == "H2SO4" {
            totalEq = "2H₂O =(电解) 2H₂↑ + O₂↑"
        } else if anode == "C" && electrolyte == "AgNO3" {
            totalEq = "4AgNO₃ + 2H₂O =(电解) 4Ag + O₂↑ + 4HNO₃"
        } else {
            totalEq = "活性 \(anode) 阳极溶解 + 阴极还原"
        }

        return ElectroRule(
            anodeEq: anodeEq, cathodeEq: cathodeEq, totalEq: totalEq,
            anodeGasColor: anodeGas, cathodeGasColor: cathodeGas,
            plateColor: plateColor, makesCathodeOH: makesOH,
            anodeDissolves: anodeDissolves, fadesBlue: fadesBlue
        )
    }

    var body: some View {
        ZStack {
            // 60FPS Electrolytic Cell Canvas
            GeometryReader { geo in
                TimelineView(.animation) { timeline in
                    Canvas { ctx, size in
                        renderCell(ctx: &ctx, size: size)
                    }
                    .onChange(of: timeline.date) { _, newDate in
                        let dt = min(0.04, lastDate.map { newDate.timeIntervalSince($0) } ?? (1.0 / 60.0))
                        lastDate = newDate
                        stepCell(dt: dt, size: geo.size)
                    }
                }
                .background(Color.white)
            }
            .ignoresSafeArea()

            // Right-edge swipe hint to Nuclear Physics Chamber
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35)) { selectedPage = 3 }
                } label: {
                    VStack(spacing: 4) {
                        Text("‹‹").font(.system(size: 13, weight: .black))
                        Text("左\n滑\n核\n物\n理")
                            .font(.system(size: 13, weight: .heavy))
                            .multilineTextAlignment(.center)
                    }
                    .foregroundColor(.purple)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 9)
                    .background(Color.purple.opacity(0.22))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.purple.opacity(0.68), lineWidth: 1.5))
                    .cornerRadius(16)
                }
            }

            // Top Equation & Power Bar
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Button {
                        withAnimation(.spring(response: 0.35)) { selectedPage = 1 }
                    } label: {
                        Text("‹ 器材台")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .frame(height: 33)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }

                    Text(String(format: "⚡ %.1fV · %.2fA", voltage, powerOn ? voltage * 1.5 : 0))
                        .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 9)
                        .frame(height: 33)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                    Spacer()

                    Button("酚酞") { phenolAdded.toggle() }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(phenolAdded ? .pink : .white)
                        .padding(.horizontal, 9)
                        .frame(height: 33)
                        .background(phenolAdded ? Color.pink.opacity(0.25) : Color.white.opacity(0.1))
                        .clipShape(Capsule())

                    Button(powerOn ? "⏹ 断电" : "⚡ 通电") { powerOn.toggle() }
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .frame(height: 33)
                        .background(powerOn ? Color.red.opacity(0.85) : Color.cyan.opacity(0.88))
                        .clipShape(Capsule())
                }

                VStack(spacing: 3) {
                    eqRow(tag: "阳极 (+)", color: .red.opacity(0.9), text: currentRule.anodeEq)
                    eqRow(tag: "阴极 (-)", color: .cyan, text: currentRule.cathodeEq)
                    eqRow(tag: "总反应", color: .yellow, text: currentRule.totalEq)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.cyan.opacity(0.3), lineWidth: 1))
                .cornerRadius(14)

                // Real-Time Faraday's Law Quantitative Calculation Card
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
                    calcRow(k: "电量 Q=It", v: chargeC >= 1000 ? String(format: "%.2f kC", chargeC / 1000) : "\(Int(chargeC.rounded())) C", color: .yellow)
                    calcRow(k: "转移 n(e⁻)", v: String(format: "%.4f mol", electronMol), color: .cyan)
                    calcRow(k: anodeQuantitative.label, v: anodeQuantitative.value, color: .red.opacity(0.9))
                    calcRow(k: cathodeQuantitative.label, v: cathodeQuantitative.value, color: .cyan)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(Color(red: 0.04, green: 0.06, blue: 0.10).opacity(0.84))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.14), lineWidth: 1))
                .cornerRadius(12)

                Spacer()

                // Bottom Free Configuration Dock
                VStack(spacing: 7) {
                    pillRow(label: "电解质", items: electrolytes, selected: electrolyte, activeColor: .cyan) {
                        electrolyte = $0; resetProgress()
                    }
                    pillRow(label: "阳极(+)", items: anodes, selected: anode, activeColor: .red) {
                        anode = $0; resetProgress()
                    }
                    pillRow(label: "阴极(-)", items: cathodes, selected: cathode, activeColor: .cyan) {
                        cathode = $0; resetProgress()
                    }
                    HStack(spacing: 8) {
                        Text("直流电压")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 48, alignment: .leading)
                        Slider(value: $voltage, in: 0...12, step: 0.5)
                            .tint(.cyan)
                        Text(String(format: "%.1fV", voltage))
                            .font(.system(size: 11.5, weight: .bold).monospacedDigit())
                            .foregroundColor(.cyan)
                            .frame(width: 38, alignment: .trailing)
                    }
                }
                .padding(12)
                .background(Color(red: 0.06, green: 0.08, blue: 0.12).opacity(0.9))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.14), lineWidth: 1))
                .cornerRadius(18)
                .padding(.bottom, 6)
            }
            .padding(.horizontal, 10)
            .padding(.top, 6)
        }
    }

    private func eqRow(tag: String, color: Color, text: String) -> some View {
        HStack {
            Text(tag).font(.system(size: 11.5, weight: .bold)).foregroundColor(color)
            Spacer()
            ChemEquationText(raw: text, fontSize: 11.5, color: .white)
        }
    }

    private func pillRow(label: String, items: [(id: String, label: String)], selected: String, activeColor: Color, onSelect: @escaping (String) -> Void) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.gray)
                .frame(width: 48, alignment: .leading)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(items, id: \.id) { item in
                        Button(item.label) { onSelect(item.id) }
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(selected == item.id ? .white : .gray)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(selected == item.id ? activeColor.opacity(0.32) : Color.white.opacity(0.06))
                            .overlay(Capsule().stroke(selected == item.id ? activeColor : Color.white.opacity(0.12), lineWidth: 1))
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private var anodeQuantitative: (label: String, value: String) {
        let ne = electronMol
        let vm = 22.4
        if anode == "Cu" { let n = ne / 2; return ("阳极溶 Cu", String(format: "%.4f mol · %.2fg", n, n * 63.55)) }
        if anode == "Fe" { let n = ne / 2; return ("阳极溶 Fe", String(format: "%.4f mol · %.2fg", n, n * 55.85)) }
        if anode == "Ag" { return ("阳极溶 Ag", String(format: "%.4f mol · %.2fg", ne, ne * 107.87)) }
        if electrolyte == "CuCl2" || electrolyte == "NaCl" {
            let n = ne / 2; let ml = n * vm * 1000
            return ("阳极 Cl₂", ml >= 1000 ? String(format: "%.4f mol · %.2fL", n, ml / 1000) : String(format: "%.4f mol · %dmL", n, Int(ml.rounded())))
        }
        let n = ne / 4; let ml = n * vm * 1000
        return ("阳极 O₂", ml >= 1000 ? String(format: "%.4f mol · %.2fL", n, ml / 1000) : String(format: "%.4f mol · %dmL", n, Int(ml.rounded())))
    }

    private var cathodeQuantitative: (label: String, value: String) {
        let ne = electronMol
        let vm = 22.4
        if electrolyte == "AgNO3" || anode == "Ag" { return ("阴极析 Ag", String(format: "%.4f mol · %.2fg", ne, ne * 107.87)) }
        if electrolyte == "CuCl2" || electrolyte == "CuSO4" || anode == "Cu" {
            let n = ne / 2; return ("阴极析 Cu", String(format: "%.4f mol · %.2fg", n, n * 63.55))
        }
        let n = ne / 2; let ml = n * vm * 1000
        return ("阴极 H₂", ml >= 1000 ? String(format: "%.4f mol · %.2fL", n, ml / 1000) : String(format: "%.4f mol · %dmL", n, Int(ml.rounded())))
    }

    private func calcRow(k: String, v: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Text(k).font(.system(size: 10.5, weight: .semibold)).foregroundColor(.gray)
            Spacer()
            Text(v).font(.system(size: 10.5, weight: .bold).monospacedDigit()).foregroundColor(color).lineLimit(1)
        }
    }

    private func resetProgress() {
        chargeC = 0
        electronMol = 0
        anodeWear = 0
        cathodePlate = 0
        alkaliCloud = 0
        solFade = 0
        bubbles.removeAll()
    }

    private func stepCell(dt: Double, size: CGSize) {
        simTime += dt
        let rule = currentRule
        let current = powerOn ? (voltage / 12.0) : 0
        let anX = size.width * 0.28
        let catX = size.width * 0.72
        let liqTop = size.height * 0.44
        let liqBot = size.height - 170

        if current > 0.02 {
            let amp = voltage * 1.5
            chargeC += amp * dt * 30.0
            electronMol = chargeC / 96485.0
            if rule.anodeDissolves { anodeWear = min(0.65, anodeWear + current * dt * 0.055) }
            if rule.plateColor != nil { cathodePlate = min(1.0, cathodePlate + current * dt * 0.085) }
            if rule.makesCathodeOH { alkaliCloud = min(1.0, alkaliCloud + current * dt * 0.14) }
            if rule.fadesBlue { solFade = min(0.75, solFade + current * dt * 0.04) }

            if let ag = rule.anodeGasColor, Double.random(in: 0...1) < current * dt * 16 {
                bubbles.append((x: anX + CGFloat.random(in: -9...9), y: CGFloat.random(in: (liqTop + 18)...max(liqTop + 30, liqBot - 24)), vy: -CGFloat.random(in: 48...102), r: CGFloat.random(in: 1.8...4.6), color: ag))
            }
            let h2Mult: Double = (electrolyte == "H2SO4" && anode == "C") ? 32 : 22
            if let cg = rule.cathodeGasColor, Double.random(in: 0...1) < current * dt * h2Mult {
                bubbles.append((x: catX + CGFloat.random(in: -9...9), y: CGFloat.random(in: (liqTop + 18)...max(liqTop + 30, liqBot - 24)), vy: -CGFloat.random(in: 54...116), r: CGFloat.random(in: 1.8...4.8), color: cg))
            }
        }

        for i in stride(from: bubbles.count - 1, through: 0, by: -1) {
            bubbles[i].y += bubbles[i].vy * CGFloat(dt)
            if bubbles[i].y < liqTop { bubbles.remove(at: i) }
        }
    }

    private func renderCell(ctx: inout GraphicsContext, size: CGSize) {
        let W = size.width, H = size.height
        let anX = W * 0.28, catX = W * 0.72
        let wireTop = H * 0.29, rodTop = H * 0.36
        let liqTop = H * 0.44, liqBot = H - 170
        let rule = currentRule

        // Electrolyte body
        let baseCol: RGBAColor = {
            switch electrolyte {
            case "CuCl2": return RGBAColor(r: 24, g: 178, b: 172, a: 0.50)
            case "CuSO4": return RGBAColor(r: 32, g: 160, b: 255, a: 0.52)
            default: return RGBAColor(r: 195, g: 224, b: 250, a: 0.26)
            }
        }()
        let faded = baseCol.interpolated(to: RGBAColor(r: 190, g: 220, b: 248, a: 0.24), progress: solFade)
        var liqPath = Path()
        liqPath.move(to: CGPoint(x: 0, y: liqTop))
        for x in stride(from: CGFloat(0), through: W, by: 16) {
            let wy = liqTop + CGFloat(sin(simTime * 1.8 + Double(x) * 0.015) * 2.2)
            liqPath.addLine(to: CGPoint(x: x, y: wy))
        }
        liqPath.addLine(to: CGPoint(x: W, y: H))
        liqPath.addLine(to: CGPoint(x: 0, y: H))
        liqPath.closeSubpath()
        ctx.fill(liqPath, with: .color(faded.swiftUIColor))

        // Pink alkali cloud at cathode
        if phenolAdded && alkaliCloud > 0.02 {
            let r = CGFloat(32 + alkaliCloud * 68)
            let center = CGPoint(x: catX, y: (liqTop + liqBot) * 0.5)
            ctx.fill(
                Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                with: .radialGradient(Gradient(colors: [Color.pink.opacity(0.7 * alkaliCloud), .clear]), center: center, startRadius: 6, endRadius: r)
            )
        }

        // External wire & DC supply
        var wire = Path()
        wire.move(to: CGPoint(x: anX, y: rodTop))
        wire.addLine(to: CGPoint(x: anX, y: wireTop))
        wire.addLine(to: CGPoint(x: catX, y: wireTop))
        wire.addLine(to: CGPoint(x: catX, y: rodTop))
        ctx.stroke(wire, with: .color(.gray.opacity(0.75)), lineWidth: 3)

        // Flowing electrons
        if powerOn && voltage > 0.2 {
            let seg1 = rodTop - wireTop, seg2 = catX - anX
            let totalLen = seg1 * 2 + seg2
            for i in 0..<12 {
                let t = (Double(i) / 12.0 + simTime * (voltage / 12.0) * 0.55).truncatingRemainder(dividingBy: 1.0)
                let d = CGFloat(t) * totalLen
                let pt: CGPoint = d < seg1 ? CGPoint(x: anX, y: rodTop - d)
                    : (d < seg1 + seg2 ? CGPoint(x: anX + (d - seg1), y: wireTop)
                       : CGPoint(x: catX, y: wireTop + (d - seg1 - seg2)))
                ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 3.2, y: pt.y - 3.2, width: 6.4, height: 6.4)), with: .color(.cyan))
            }
        }

        // Anode & Cathode Rods
        let rodH = max(60, liqBot - rodTop - 10)
        let anW = max(8, CGFloat(18 * (1 - anodeWear * 0.55)))
        let catW: CGFloat = 18
        ctx.fill(Path(CGRect(x: anX - anW / 2, y: rodTop, width: anW, height: rodH)), with: .color(rodColor(anode)))
        ctx.fill(Path(CGRect(x: catX - catW / 2, y: rodTop, width: catW, height: rodH)), with: .color(rodColor(cathode)))

        if let pCol = rule.plateColor, cathodePlate > 0.02 {
            let extra = CGFloat(cathodePlate * 6.5)
            ctx.fill(Path(CGRect(x: catX - catW / 2 - extra, y: liqTop + 2, width: catW + extra * 2, height: max(20, rodTop + rodH - liqTop))), with: .color(pCol))
        }

        // Bubbles
        for b in bubbles {
            ctx.fill(Path(ellipseIn: CGRect(x: b.x - b.r, y: b.y - b.r, width: b.r * 2, height: b.r * 2)), with: .color(b.color))
        }
    }

    private func rodColor(_ id: String) -> Color {
        switch id {
        case "Cu": return Color(red: 0.85, green: 0.47, blue: 0.27)
        case "Fe": return Color(red: 0.50, green: 0.56, blue: 0.64)
        case "Ag": return Color(red: 0.90, green: 0.93, blue: 0.96)
        default: return Color(red: 0.25, green: 0.30, blue: 0.38)
        }
    }
}
