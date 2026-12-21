import SwiftUI

/// Page 1 (Between Beaker and Electrolytic Cell): Common Lab Apparatus Bench.
/// Features Iron Retort Stand, Graduated Burette (with stopcock & titration curve),
/// Conical Flask / Test Tube / Evaporating Dish, Alcohol Lamp (heating & evaporation crystallization),
/// Dropper (Phenolphthalein, Litmus, KSCN, AgNO3), Glass Stirring Rod, and Live pH Meter.
struct LabApparatusView: View {
    @Binding var selectedPage: Int

    enum VesselType: String, CaseIterable, Identifiable {
        case flask = "锥形瓶"
        case tube = "大试管"
        case dish = "蒸发皿"
        var id: String { rawValue }
    }

    enum BaseSolution: String, CaseIterable, Identifiable {
        case naoh = "NaOH"
        case hcl = "HCl"
        case cuso4 = "CuSO₄"
        case nacl = "NaCl"
        case fecl3 = "FeCl₃"
        var id: String { rawValue }
    }

    private struct DropParticle {
        var x: CGFloat
        var y: CGFloat
        var vy: CGFloat
        var color: Color
    }

    private struct SteamParticle {
        var x: CGFloat
        var y: CGFloat
        var vy: CGFloat
        var r: CGFloat
        var alpha: Double
    }

    @State private var vessel: VesselType = .flask
    @State private var baseSol: BaseSolution = .naoh
    @State private var volML: Double = 20.0
    @State private var buretteAddedML: Double = 0.0
    @State private var buretteOpen: Bool = false
    @State private var lampOn: Bool = false
    @State private var tempC: Double = 22.0
    @State private var indicator: String = "none" // none, phenol, litmus
    @State private var hasFeSCN: Bool = false
    @State private var hasAgCl: Bool = false
    @State private var crystals: Double = 0.0
    @State private var stirTimer: Double = 0.0
    @State private var simTime: Double = 0.0
    @State private var lastDate: Date? = nil
    @State private var dropAcc: Double = 0.0

    @State private var drops: [DropParticle] = []
    @State private var steam: [SteamParticle] = []

    // MARK: - Chemical State Computation
    private var currentPH: Double {
        let added = buretteAddedML
        switch baseSol {
        case .naoh:
            // Titrating 20.00 mL 0.1 mol/L NaOH with 0.1 mol/L HCl
            let diff = 20.0 - added
            if abs(diff) < 0.08 { return 7.0 }
            if diff > 0 {
                let cOH = (diff * 0.1) / (20.0 + added)
                return min(13.8, max(7.0, 14.0 + log10(max(1e-7, cOH))))
            } else {
                let cH = (-diff * 0.1) / (20.0 + added)
                return max(1.0, min(7.0, -log10(max(1e-7, cH))))
            }
        case .hcl:
            // Titrating 20.00 mL 0.1 mol/L HCl with 0.1 mol/L NaOH
            let diff = 20.0 - added
            if abs(diff) < 0.08 { return 7.0 }
            if diff > 0 {
                let cH = (diff * 0.1) / (20.0 + added)
                return max(1.0, min(7.0, -log10(max(1e-7, cH))))
            } else {
                let cOH = (-diff * 0.1) / (20.0 + added)
                return min(13.8, max(7.0, 14.0 + log10(max(1e-7, cOH))))
            }
        case .cuso4: return 4.6
        case .fecl3: return 2.8
        case .nacl: return 7.0
        }
    }

    private var liquidColor: Color {
        if hasFeSCN {
            return Color(red: 0.72, green: 0.07, blue: 0.09, opacity: 0.88)
        }
        if baseSol == .cuso4 {
            return Color(red: 0.10, green: 0.54, blue: 0.96, opacity: 0.72)
        }
        if baseSol == .fecl3 {
            return Color(red: 0.84, green: 0.56, blue: 0.10, opacity: 0.76)
        }
        if indicator == "phenol" {
            if currentPH >= 8.2 {
                let intensity = min(1.0, (currentPH - 8.2) / 2.2)
                return Color(red: 0.95, green: 0.18, blue: 0.58, opacity: 0.35 + 0.50 * intensity)
            }
            return Color(red: 0.75, green: 0.88, blue: 0.98, opacity: 0.28)
        }
        if indicator == "litmus" {
            if currentPH < 5.0 { return Color(red: 0.94, green: 0.24, blue: 0.24, opacity: 0.68) }
            if currentPH > 8.0 { return Color(red: 0.20, green: 0.52, blue: 0.98, opacity: 0.68) }
            return Color(red: 0.65, green: 0.36, blue: 0.95, opacity: 0.62)
        }
        return Color(red: 0.75, green: 0.88, blue: 0.98, opacity: 0.28)
    }

    private var buretteLabel: String {
        switch baseSol {
        case .naoh: return "酸式滴定管 (0.1M HCl)"
        case .hcl: return "碱式滴定管 (0.1M NaOH)"
        default: return "滴定管 (蒸馏水/试剂)"
        }
    }

    private var statusEquation: String {
        if crystals > 0.35 {
            if baseSol == .cuso4 { return "CuSO₄ + 5H₂O =(蒸发浓缩) CuSO₄·5H₂O" }
            if baseSol == .nacl { return "NaCl(aq) =(蒸发结晶) NaCl(s)" }
            return "蒸发浓缩：溶剂汽化，底部析出白色溶质晶体"
        }
        if hasFeSCN {
            return "Fe³⁺ + 3SCN⁻ ⇌ Fe(SCN)₃（溶液呈血红色，检验 Fe³⁺）"
        }
        if hasAgCl {
            return "Ag⁺ + Cl⁻ = AgCl↓（产生白色不溶于酸的沉淀）"
        }
        if baseSol == .naoh {
            if abs(buretteAddedML - 20.0) <= 0.5 {
                return "🎯 到达滴定终点！HCl + NaOH = NaCl + H₂O (V = 20.00 mL, pH = 7.0)"
            }
            return "酸碱中和滴定：NaOH + HCl = NaCl + H₂O（已滴加 \(String(format: "%.1f", buretteAddedML)) mL）"
        }
        if baseSol == .hcl {
            if abs(buretteAddedML - 20.0) <= 0.5 {
                return "🎯 到达滴定终点！NaOH + HCl = NaCl + H₂O (V = 20.00 mL, pH = 7.0)"
            }
            return "酸碱中和滴定：HCl + NaOH = NaCl + H₂O（已滴加 \(String(format: "%.1f", buretteAddedML)) mL）"
        }
        if lampOn && tempC >= 96 {
            return "酒精灯外焰加热沸腾中（\(Int(tempC))°C）· 蒸发浓缩"
        }
        return "常见化学实验器材台：自由组合滴定管、酒精灯、滴管与玻璃棒"
    }

    var body: some View {
        ZStack {
            // 60FPS Apparatus Canvas
            GeometryReader { geo in
                TimelineView(.animation) { timeline in
                    Canvas { ctx, size in
                        renderApparatus(ctx: &ctx, size: size)
                    }
                    .onChange(of: timeline.date) { _, newDate in
                        let dt = min(0.04, lastDate.map { newDate.timeIntervalSince($0) } ?? (1.0 / 60.0))
                        lastDate = newDate
                        stepApparatus(dt: dt, size: geo.size)
                    }
                }
                .background(Color.white)
            }
            .ignoresSafeArea()

            // Right-Edge Swipe Hint Pill -> Electrolytic Cell (Page 2)
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35)) { selectedPage = 2 }
                } label: {
                    VStack(spacing: 4) {
                        Text("‹‹").font(.system(size: 13, weight: .black))
                        Text("左\n滑\n电\n解\n池")
                            .font(.system(size: 13, weight: .heavy))
                            .multilineTextAlignment(.center)
                    }
                    .foregroundColor(.cyan)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 9)
                    .background(Color.cyan.opacity(0.22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.cyan.opacity(0.65), lineWidth: 1.5)
                    )
                    .cornerRadius(16)
                    .shadow(color: .cyan.opacity(0.35), radius: 10)
                }
            }

            // UI Overlay
            VStack(spacing: 8) {
                // Top Bar
                HStack(spacing: 6) {
                    Button {
                        withAnimation(.spring(response: 0.35)) { selectedPage = 0 }
                    } label: {
                        Text("‹ 烧杯")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .frame(height: 33)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }

                    Text(String(format: "🌡️ %d°C · pH %.1f", Int(tempC.rounded()), currentPH))
                        .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                        .foregroundColor(.green)
                        .padding(.horizontal, 9)
                        .frame(height: 33)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                    Spacer()

                    Button("🥢 搅拌") {
                        stirTimer = 2.4
                    }
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(stirTimer > 0 ? .cyan : .white)
                    .padding(.horizontal, 9)
                    .frame(height: 33)
                    .background(stirTimer > 0 ? Color.cyan.opacity(0.25) : Color.white.opacity(0.1))
                    .clipShape(Capsule())

                    Button("重置") {
                        resetBench()
                    }
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.red.opacity(0.9))
                    .padding(.horizontal, 9)
                    .frame(height: 33)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())

                    Button(lampOn ? "🧢 熄灯" : "🔥 点灯") {
                        lampOn.toggle()
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 11)
                    .frame(height: 33)
                    .background(lampOn ? Color.orange.opacity(0.85) : Color.green.opacity(0.75))
                    .clipShape(Capsule())
                }

                // Live Equation & Titration Status Card
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("🧪 \(buretteLabel)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.green)
                        Spacer()
                        Text(String(format: "已滴定 %.2f mL · 液量 %.1f mL", buretteAddedML, volML))
                            .font(.system(size: 10.5, weight: .semibold).monospacedDigit())
                            .foregroundColor(.white.opacity(0.72))
                    }
                    ChemEquationText(raw: statusEquation, fontSize: 12.5, color: .white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.green.opacity(0.35), lineWidth: 1))
                .cornerRadius(14)

                Spacer()

                // Bottom Apparatus Control Dock
                VStack(spacing: 7) {
                    // Row 1: Vessel Selector
                    HStack(spacing: 6) {
                        Text("容器")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 34, alignment: .leading)
                        ForEach(VesselType.allCases) { v in
                            Button(v.rawValue) {
                                vessel = v
                            }
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(vessel == v ? .black : .white.opacity(0.85))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(vessel == v ? Color.green : Color.white.opacity(0.1))
                            .clipShape(Capsule())
                        }
                        Spacer()
                    }

                    // Row 2: Base Solution Selector
                    HStack(spacing: 5) {
                        Text("底液")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 34, alignment: .leading)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                ForEach(BaseSolution.allCases) { s in
                                    Button(s.rawValue) {
                                        baseSol = s
                                        resetBench(keepVessel: true)
                                    }
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundColor(baseSol == s ? .black : .white.opacity(0.85))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(baseSol == s ? Color.cyan : Color.white.opacity(0.1))
                                    .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    // Row 3: Burette Controls
                    HStack(spacing: 6) {
                        Text("滴定")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 34, alignment: .leading)
                        Button("💧 滴加 1.0 mL") {
                            addBuretteVolume(1.0)
                        }
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.blue.opacity(0.72))
                        .clipShape(Capsule())

                        Button(buretteOpen ? "⏹ 关闭旋塞" : "🚰 打开旋塞") {
                            buretteOpen.toggle()
                        }
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(buretteOpen ? Color.red.opacity(0.8) : Color.green.opacity(0.7))
                        .clipShape(Capsule())
                        Spacer()
                    }

                    // Row 4: Dropper Reagents
                    HStack(spacing: 5) {
                        Text("滴管")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(.gray)
                            .frame(width: 34, alignment: .leading)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                dropperButton("滴酚酞", active: indicator == "phenol", color: .pink) {
                                    indicator = "phenol"
                                    spawnDrop(color: .pink.opacity(0.75))
                                }
                                dropperButton("滴石蕊", active: indicator == "litmus", color: .purple) {
                                    indicator = "litmus"
                                    spawnDrop(color: .purple.opacity(0.8))
                                }
                                dropperButton("滴KSCN", active: hasFeSCN, color: .red) {
                                    if baseSol == .fecl3 { hasFeSCN = true }
                                    spawnDrop(color: .white.opacity(0.8))
                                }
                                dropperButton("滴AgNO₃", active: hasAgCl, color: .gray) {
                                    if baseSol == .hcl || baseSol == .nacl { hasAgCl = true }
                                    spawnDrop(color: .white.opacity(0.9))
                                }
                            }
                        }
                    }
                }
                .padding(11)
                .background(Color(white: 0.08).opacity(0.88))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.14), lineWidth: 1))
                .cornerRadius(16)
            }
            .padding(.horizontal, 10)
            .padding(.top, 6)
            .padding(.bottom, 12)
        }
    }

    private func dropperButton(_ title: String, active: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(active ? .white : .white.opacity(0.85))
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(active ? color.opacity(0.75) : Color.white.opacity(0.1))
            .clipShape(Capsule())
    }

    // MARK: - Simulation Actions
    private func resetBench(keepVessel: Bool = false) {
        if !keepVessel { vessel = .flask }
        volML = 20.0
        buretteAddedML = 0.0
        buretteOpen = false
        lampOn = false
        tempC = 22.0
        indicator = "none"
        hasFeSCN = false
        hasAgCl = false
        crystals = 0.0
        stirTimer = 0.0
        drops.removeAll()
        steam.removeAll()
    }

    private func addBuretteVolume(_ ml: Double) {
        guard buretteAddedML < 45.0 else {
            buretteOpen = false
            return
        }
        buretteAddedML = min(45.0, buretteAddedML + ml)
        volML = min(65.0, volML + ml)
        spawnDrop(color: Color.cyan.opacity(0.85))
    }

    private func spawnDrop(color: Color) {
        drops.append(DropParticle(x: 0, y: 0, vy: 110, color: color))
    }

    private func stepApparatus(dt: Double, size: CGSize) {
        simTime += dt

        if stirTimer > 0 {
            stirTimer = max(0, stirTimer - dt)
        }

        // Continuous burette dripping
        if buretteOpen && buretteAddedML < 45.0 {
            let add = dt * 2.6
            buretteAddedML = min(45.0, buretteAddedML + add)
            volML = min(65.0, volML + add)
            dropAcc += dt
            if dropAcc >= 0.14 {
                dropAcc = 0
                spawnDrop(color: Color.cyan.opacity(0.85))
            }
        }

        // Alcohol lamp heating & evaporation crystallization
        if lampOn {
            tempC = min(100.0, tempC + dt * 26.0)
            if tempC >= 95.0 && volML > 1.5 {
                let evapRate = (vessel == .dish ? 2.4 : 1.1) * dt
                volML = max(1.5, volML - evapRate)
                if baseSol == .cuso4 || baseSol == .nacl {
                    crystals = min(1.0, crystals + evapRate * 0.065)
                }
                if Double.random(in: 0...1) < 0.35 {
                    steam.append(SteamParticle(
                        x: CGFloat.random(in: -24...24),
                        y: 0,
                        vy: CGFloat.random(in: -55 ... -30),
                        r: CGFloat.random(in: 4...9),
                        alpha: 0.55
                    ))
                }
            }
        } else {
            tempC = max(22.0, tempC - dt * 6.0)
        }

        // Update falling drops
        for i in drops.indices.reversed() {
            drops[i].y += drops[i].vy * dt
            drops[i].vy += 260 * dt
            if drops[i].y > 145 {
                drops.remove(at: i)
            }
        }

        // Update rising steam
        for i in steam.indices.reversed() {
            steam[i].y += steam[i].vy * dt
            steam[i].r += dt * 7
            steam[i].alpha -= dt * 0.42
            if steam[i].alpha <= 0 {
                steam.remove(at: i)
            }
        }
    }

    // MARK: - Canvas Rendering
    private func renderApparatus(ctx: inout GraphicsContext, size: CGSize) {
        let cx = size.width * 0.50
        let standX = cx - 96
        let tableY = size.height * 0.64
        let vesselBaseY = tableY - 72
        let buretteTipY = vesselBaseY - 122

        // 1. Subtle lab bench surface line
        var benchLine = Path()
        benchLine.move(to: CGPoint(x: 24, y: tableY))
        benchLine.addLine(to: CGPoint(x: size.width - 24, y: tableY))
        ctx.stroke(benchLine, with: .color(.white.opacity(0.18)), lineWidth: 2)

        // 2. Iron Retort Stand (铁架台)
        let baseRect = CGRect(x: standX - 32, y: tableY - 10, width: 120, height: 10)
        ctx.fill(Path(roundedRect: baseRect, cornerRadius: 3), with: .color(Color(white: 0.28)))
        let rodRect = CGRect(x: standX - 4, y: buretteTipY - 118, width: 8, height: tableY - (buretteTipY - 118))
        ctx.fill(Path(rodRect), with: .color(Color(white: 0.48)))

        // Burette clamp arm
        let clampY = buretteTipY - 58
        let clampRect = CGRect(x: standX + 4, y: clampY - 3, width: cx - standX - 12, height: 6)
        ctx.fill(Path(clampRect), with: .color(Color(white: 0.56)))

        // Iron ring + wire gauze (石棉网) under vessel
        let ringRect = CGRect(x: standX + 4, y: vesselBaseY + 2, width: cx - standX + 42, height: 5)
        ctx.fill(Path(ringRect), with: .color(Color(white: 0.44)))

        // 3. Graduated Burette (滴定管)
        let burTop = buretteTipY - 112
        let burRect = CGRect(x: cx - 7, y: burTop, width: 14, height: 96)
        ctx.stroke(Path(burRect), with: .color(.white.opacity(0.55)), lineWidth: 1.5)
        // Liquid inside burette
        let fillFrac = max(0.05, 1.0 - buretteAddedML / 50.0)
        let burLiqH = 88.0 * fillFrac
        let burLiqRect = CGRect(x: cx - 5.5, y: burTop + 94 - burLiqH, width: 11, height: burLiqH)
        ctx.fill(Path(burLiqRect), with: .color(Color.cyan.opacity(0.32)))
        // Graduation ticks
        for i in 0..<8 {
            let ty = burTop + 10 + CGFloat(i) * 10
            var tick = Path()
            tick.move(to: CGPoint(x: cx - 7, y: ty))
            tick.addLine(to: CGPoint(x: cx - 1, y: ty))
            ctx.stroke(tick, with: .color(.white.opacity(0.5)), lineWidth: 1)
        }
        // Tapered tip & stopcock
        var tip = Path()
        tip.move(to: CGPoint(x: cx - 6, y: buretteTipY - 16))
        tip.addLine(to: CGPoint(x: cx - 1.5, y: buretteTipY))
        tip.addLine(to: CGPoint(x: cx + 1.5, y: buretteTipY))
        tip.addLine(to: CGPoint(x: cx + 6, y: buretteTipY - 16))
        ctx.stroke(tip, with: .color(.white.opacity(0.6)), lineWidth: 1.4)
        // Stopcock valve
        let valveColor: Color = buretteOpen ? .green : .red
        let valveRect = CGRect(x: cx - 13, y: buretteTipY - 14, width: 26, height: 5)
        ctx.fill(Path(roundedRect: valveRect, cornerRadius: 2.5), with: .color(valveColor))

        // 4. Falling droplets from burette
        for d in drops {
            let dy = buretteTipY + 4 + d.y
            let dropRect = CGRect(x: cx - 3, y: dy - 4, width: 6, height: 8)
            ctx.fill(Path(ellipseIn: dropRect), with: .color(d.color))
        }

        // 5. Vessel + Liquid + Precipitate/Crystals
        let fillRatio = min(0.85, max(0.08, volML / 60.0))
        let sway = sin(simTime * (stirTimer > 0 ? 11.0 : 2.2)) * (stirTimer > 0 ? 4.0 : 1.2)

        switch vessel {
        case .flask:
            // Conical Flask (锥形瓶)
            var flaskPath = Path()
            flaskPath.move(to: CGPoint(x: cx - 14, y: vesselBaseY - 92))
            flaskPath.addLine(to: CGPoint(x: cx - 14, y: vesselBaseY - 62))
            flaskPath.addLine(to: CGPoint(x: cx - 48, y: vesselBaseY - 4))
            flaskPath.addQuadCurve(to: CGPoint(x: cx - 42, y: vesselBaseY), control: CGPoint(x: cx - 48, y: vesselBaseY))
            flaskPath.addLine(to: CGPoint(x: cx + 42, y: vesselBaseY))
            flaskPath.addQuadCurve(to: CGPoint(x: cx + 48, y: vesselBaseY - 4), control: CGPoint(x: cx + 48, y: vesselBaseY))
            flaskPath.addLine(to: CGPoint(x: cx + 14, y: vesselBaseY - 62))
            flaskPath.addLine(to: CGPoint(x: cx + 14, y: vesselBaseY - 92))

            // Liquid fill inside flask
            let liqH = CGFloat(fillRatio) * 58.0
            let halfW = 46.0 - (liqH / 58.0) * 30.0
            var liq = Path()
            liq.move(to: CGPoint(x: cx - halfW, y: vesselBaseY - liqH + sway))
            liq.addLine(to: CGPoint(x: cx + halfW, y: vesselBaseY - liqH - sway))
            liq.addLine(to: CGPoint(x: cx + 45, y: vesselBaseY - 1))
            liq.addLine(to: CGPoint(x: cx - 45, y: vesselBaseY - 1))
            liq.closeSubpath()
            ctx.fill(liq, with: .color(liquidColor))
            ctx.stroke(flaskPath, with: .color(.white.opacity(0.65)), lineWidth: 2)

        case .tube:
            // Large Test Tube (大试管)
            let tubeRect = CGRect(x: cx - 18, y: vesselBaseY - 102, width: 36, height: 102)
            let liqH = CGFloat(fillRatio) * 76.0
            let liqRect = CGRect(x: cx - 16, y: vesselBaseY - liqH, width: 32, height: liqH)
            ctx.fill(Path(roundedRect: liqRect, cornerRadius: 12), with: .color(liquidColor))
            ctx.stroke(Path(roundedRect: tubeRect, cornerRadius: 16), with: .color(.white.opacity(0.68)), lineWidth: 2)

        case .dish:
            // Porcelain Evaporating Dish (蒸发皿)
            var dish = Path()
            dish.move(to: CGPoint(x: cx - 54, y: vesselBaseY - 34))
            dish.addQuadCurve(to: CGPoint(x: cx, y: vesselBaseY), control: CGPoint(x: cx - 44, y: vesselBaseY))
            dish.addQuadCurve(to: CGPoint(x: cx + 54, y: vesselBaseY - 34), control: CGPoint(x: cx + 44, y: vesselBaseY))
            let liqH = CGFloat(fillRatio) * 26.0
            var liq = Path()
            liq.move(to: CGPoint(x: cx - 42, y: vesselBaseY - liqH))
            liq.addLine(to: CGPoint(x: cx + 42, y: vesselBaseY - liqH))
            liq.addQuadCurve(to: CGPoint(x: cx, y: vesselBaseY - 2), control: CGPoint(x: cx + 32, y: vesselBaseY - 2))
            liq.addQuadCurve(to: CGPoint(x: cx - 42, y: vesselBaseY - liqH), control: CGPoint(x: cx - 32, y: vesselBaseY - 2))
            ctx.fill(liq, with: .color(liquidColor))
            ctx.stroke(dish, with: .color(.white.opacity(0.82)), lineWidth: 2.8)
        }

        // White AgCl precipitate layer at bottom
        if hasAgCl {
            let pptRect = CGRect(x: cx - 26, y: vesselBaseY - 8, width: 52, height: 7)
            ctx.fill(Path(roundedRect: pptRect, cornerRadius: 3.5), with: .color(.white.opacity(0.92)))
        }

        // Evaporated Crystals (CuSO4·5H2O blue or NaCl white)
        if crystals > 0.1 {
            let crysColor: Color = (baseSol == .cuso4) ? Color(red: 0.16, green: 0.65, blue: 1.0) : .white
            let count = Int(crystals * 14) + 2
            for i in 0..<count {
                let ox = CGFloat((i * 19) % 44 - 22)
                let oy = CGFloat((i * 7) % 8)
                let cr = CGRect(x: cx + ox - 3, y: vesselBaseY - 8 - oy, width: 6, height: 5)
                ctx.fill(Path(cr), with: .color(crysColor.opacity(0.92)))
            }
        }

        // 6. Glass Stirring Rod (玻璃棒) when active
        if stirTimer > 0 {
            let stirX = cx + sin(simTime * 12.0) * 11.0
            var rod = Path()
            rod.move(to: CGPoint(x: stirX + 16, y: vesselBaseY - 118))
            rod.addLine(to: CGPoint(x: stirX - 4, y: vesselBaseY - 8))
            ctx.stroke(rod, with: .color(.white.opacity(0.75)), lineWidth: 3.5)
        }

        // 7. Rising Steam
        for s in steam {
            let sr = CGRect(x: cx + s.x - s.r, y: vesselBaseY - 46 + s.y - s.r, width: s.r * 2, height: s.r * 2)
            ctx.fill(Path(ellipseIn: sr), with: .color(.white.opacity(s.alpha)))
        }

        // 8. Alcohol Lamp (酒精灯) beneath vessel
        let lampBaseY = tableY - 2
        var lampBody = Path()
        lampBody.move(to: CGPoint(x: cx - 26, y: lampBaseY))
        lampBody.addLine(to: CGPoint(x: cx + 26, y: lampBaseY))
        lampBody.addLine(to: CGPoint(x: cx + 18, y: lampBaseY - 34))
        lampBody.addLine(to: CGPoint(x: cx - 18, y: lampBaseY - 34))
        lampBody.closeSubpath()
        ctx.fill(lampBody, with: .color(Color.cyan.opacity(0.16)))
        ctx.stroke(lampBody, with: .color(.white.opacity(0.55)), lineWidth: 1.6)
        // Alcohol level inside lamp
        let alcRect = CGRect(x: cx - 21, y: lampBaseY - 19, width: 42, height: 17)
        ctx.fill(Path(roundedRect: alcRect, cornerRadius: 3), with: .color(Color.blue.opacity(0.22)))
        // Lamp neck & wick
        let neckRect = CGRect(x: cx - 7, y: lampBaseY - 42, width: 14, height: 8)
        ctx.fill(Path(neckRect), with: .color(.white.opacity(0.65)))

        if lampOn {
            let flick = sin(simTime * 22.0) * 2.5
            // Outer orange flame
            var outer = Path()
            outer.move(to: CGPoint(x: cx - 10, y: lampBaseY - 42))
            outer.addQuadCurve(to: CGPoint(x: cx + flick, y: lampBaseY - 78), control: CGPoint(x: cx - 12, y: lampBaseY - 62))
            outer.addQuadCurve(to: CGPoint(x: cx + 10, y: lampBaseY - 42), control: CGPoint(x: cx + 12, y: lampBaseY - 62))
            ctx.fill(outer, with: .color(.orange.opacity(0.85)))
            // Inner blue flame core
            var inner = Path()
            inner.move(to: CGPoint(x: cx - 5, y: lampBaseY - 42))
            inner.addQuadCurve(to: CGPoint(x: cx + flick * 0.5, y: lampBaseY - 60), control: CGPoint(x: cx - 6, y: lampBaseY - 52))
            inner.addQuadCurve(to: CGPoint(x: cx + 5, y: lampBaseY - 42), control: CGPoint(x: cx + 6, y: lampBaseY - 52))
            ctx.fill(inner, with: .color(Color.cyan.opacity(0.88)))
        } else {
            // Glass lamp cap on wick
            let capRect = CGRect(x: cx - 8, y: lampBaseY - 54, width: 16, height: 13)
            ctx.stroke(Path(roundedRect: capRect, cornerRadius: 4), with: .color(.white.opacity(0.55)), lineWidth: 1.4)
        }
    }
}
