import SwiftUI

/// Page 3 (Swipe Left from Electrolytic Cell): Interactive Nuclear Physics Chamber.
/// Includes U-235 Chain Fission + Cadmium Control Rods, D-T Fusion (Artificial Sun),
/// and α/β/γ Radioactive Decay + Paper/Aluminum/Lead Shielding Penetration.
struct NuclearPhysicsView: View {
    @Binding var selectedPage: Int

    enum NuclearMode: String, CaseIterable, Identifiable {
        case fission = "⚛️ 铀-235 裂变"
        case fusion = "☀️ 氘氚核聚变"
        case decay = "☢️ α/β/γ 穿透"
        var id: String { rawValue }
    }

    enum ShieldType: String, CaseIterable, Identifiable {
        case none = "无挡板"
        case paper = "📄 纸张"
        case aluminum = "🛡️ 铝板"
        case lead = "🧱 铅板"
        var id: String { rawValue }
    }

    private struct Nucleus {
        var x: CGFloat
        var y: CGFloat
        var vx: CGFloat
        var vy: CGFloat
        var r: CGFloat
        var type: String
        var color: Color
        var label: String
    }

    private struct RayParticle {
        var x: CGFloat
        var y: CGFloat
        var vx: CGFloat
        var vy: CGFloat
        var kind: String // n, alpha, beta, gamma
        var r: CGFloat
        var color: Color
    }

    private struct NuclearFlash {
        var x: CGFloat
        var y: CGFloat
        var r: CGFloat
        var alpha: Double
        var color: Color
    }

    @State private var mode: NuclearMode = .fission
    @State private var rodDepth: Double = 0.30
    @State private var fusionTemp: Double = 40.0 // 10...150 (million °C)
    @State private var shield: ShieldType = .none

    @State private var eventsCount: Int = 0
    @State private var totalMeV: Double = 0
    @State private var nuclei: [Nucleus] = []
    @State private var particles: [RayParticle] = []
    @State private var flashes: [NuclearFlash] = []
    @State private var lastDate: Date? = nil
    @State private var canvasSize: CGSize = CGSize(width: 390, height: 844)

    var body: some View {
        ZStack {
            GeometryReader { geo in
                TimelineView(.animation) { timeline in
                    Canvas { ctx, size in
                        renderChamber(ctx: &ctx, size: size)
                    }
                    .onChange(of: timeline.date) { _, newDate in
                        canvasSize = geo.size
                        let dt = min(0.04, lastDate.map { newDate.timeIntervalSince($0) } ?? (1.0 / 60.0))
                        lastDate = newDate
                        stepChamber(dt: dt, size: geo.size)
                    }
                }
                .background(Color.white)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { val in
                            if mode == .fission && hypot(val.translation.width, val.translation.height) < 12 {
                                fireAction(at: val.location)
                            }
                        }
                )
                .onAppear {
                    canvasSize = geo.size
                    resetScene()
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 8) {
                // Top Control Bar
                HStack(spacing: 6) {
                    Button {
                        withAnimation(.spring(response: 0.35)) { selectedPage = 2 }
                    } label: {
                        Text("‹ 电解池")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .frame(height: 33)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }

                    Text("☢️ \(statusText)")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.purple)
                        .padding(.horizontal, 9)
                        .frame(height: 33)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                    Spacer()

                    Button("重置") { resetScene() }
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.red.opacity(0.9))
                        .padding(.horizontal, 9)
                        .frame(height: 33)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())

                    Button(actionButtonTitle) { fireAction(at: nil) }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .frame(height: 33)
                        .background(Color.purple.opacity(0.85))
                        .clipShape(Capsule())
                }

                // Nuclear Equation Card
                VStack(alignment: .leading, spacing: 3) {
                    Text(equationText)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Text(descText)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.75))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.purple.opacity(0.4), lineWidth: 1))
                .cornerRadius(14)

                // Quantitative Nuclear Energy & Mass Defect Card (ΔE = Δm·c²)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 4) {
                    statCell(k: mode == .fission ? "裂变次数" : (mode == .fusion ? "聚变次数" : "衰变脉冲"), v: "\(eventsCount) 次", c: .cyan)
                    statCell(k: "释放能量 ΔE", v: totalMeV >= 1000 ? String(format: "%.2f GeV", totalMeV / 1000) : String(format: "%.1f MeV", totalMeV), c: .yellow)
                    statCell(k: "质能亏损 Δm", v: String(format: "%.3f u", totalMeV / 931.5), c: .purple)
                    statCell(k: "当前状态", v: statusText, c: .orange)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(Color(red: 0.04, green: 0.06, blue: 0.10).opacity(0.84))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.14), lineWidth: 1))
                .cornerRadius(12)

                Spacer()

                // Bottom Controls Dock
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        ForEach(NuclearMode.allCases) { m in
                            Button(m.rawValue) {
                                mode = m
                                resetScene()
                            }
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(mode == m ? .white : .gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(mode == m ? Color.purple.opacity(0.38) : Color.white.opacity(0.06))
                            .overlay(Capsule().stroke(mode == m ? Color.purple : Color.white.opacity(0.12), lineWidth: 1))
                            .clipShape(Capsule())
                        }
                    }

                    if mode == .fission {
                        HStack(spacing: 8) {
                            Text("镉控制棒").font(.system(size: 11, weight: .bold)).foregroundColor(.gray)
                            Slider(value: $rodDepth, in: 0...1, step: 0.05).tint(.purple)
                            Text("插入\(Int((rodDepth * 100).rounded()))%").font(.system(size: 11, weight: .bold)).foregroundColor(.purple).frame(width: 54, alignment: .trailing)
                        }
                    } else if mode == .fusion {
                        HStack(spacing: 8) {
                            Text("约束温度").font(.system(size: 11, weight: .bold)).foregroundColor(.gray)
                            Slider(value: $fusionTemp, in: 10...150, step: 5).tint(.orange)
                            Text(fusionTemp >= 100 ? String(format: "%.2f亿°C", fusionTemp / 100) : "\(Int(fusionTemp * 100))万°C")
                                .font(.system(size: 11, weight: .bold)).foregroundColor(.orange).frame(width: 62, alignment: .trailing)
                        }
                    } else {
                        HStack(spacing: 5) {
                            ForEach(ShieldType.allCases) { s in
                                Button(s.rawValue) { shield = s }
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(shield == s ? .white : .gray)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                                    .background(shield == s ? Color.cyan.opacity(0.32) : Color.white.opacity(0.06))
                                    .clipShape(Capsule())
                            }
                        }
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

    private var actionButtonTitle: String {
        switch mode {
        case .fission: return "⚡ 发中子"
        case .fusion: return "☀️ 加氘氚"
        case .decay: return "☢️ 脉冲"
        }
    }

    private var equationText: String {
        switch mode {
        case .fission: return "²³⁵₉₂U + ¹₀n → ¹⁴¹₅₆Ba + ⁹²₃₆Kr + 3¹₀n + 200 MeV"
        case .fusion: return "²₁H + ³₁H → ⁴₂He + ¹₀n + 17.6 MeV"
        case .decay: return "α(⁴₂He) · β(⁰₋₁e) · γ(光子) 穿透力对比"
        }
    }

    private var descText: String {
        switch mode {
        case .fission: return "轻点核芯或按「发中子」触发链式反应；拉下镉控制棒可吸收中子稳控功率"
        case .fusion: return "将约束温度滑至 1亿°C 以上克服库仑斥力，点亮「人造太阳」核聚变"
        case .decay: return "切换纸张 / 铝板 / 铅板，直观观察三种射线的穿透能力差异"
        }
    }

    private var statusText: String {
        switch mode {
        case .fission: return particles.isEmpty ? "亚临界待机" : (particles.count >= 14 ? "超临界雪崩!" : (rodDepth > 0.55 ? "受控稳定" : "链式增殖"))
        case .fusion: return fusionTemp >= 100 ? "聚变点火中" : "温度不足"
        case .decay:
            switch shield {
            case .none: return "全部穿透"
            case .paper: return "已挡住 α"
            case .aluminum: return "已挡住 α, β"
            case .lead: return "阻挡 α, β, γ"
            }
        }
    }

    private func statCell(k: String, v: String, c: Color) -> some View {
        HStack(spacing: 4) {
            Text(k).font(.system(size: 10.5, weight: .semibold)).foregroundColor(.gray)
            Spacer()
            Text(v).font(.system(size: 10.5, weight: .bold).monospacedDigit()).foregroundColor(c).lineLimit(1)
        }
    }

    private func resetScene() {
        eventsCount = 0
        totalMeV = 0
        nuclei.removeAll()
        particles.removeAll()
        flashes.removeAll()
        let topB = canvasSize.height * 0.36
        let botB = canvasSize.height - 145
        let midH = max(120, botB - topB)

        if mode == .fission {
            for _ in 0..<28 {
                nuclei.append(Nucleus(x: CGFloat.random(in: 34...(canvasSize.width - 34)), y: CGFloat.random(in: (topB + 20)...(topB + midH - 20)), vx: CGFloat.random(in: -7...7), vy: CGFloat.random(in: -7...7), r: 12, type: "U235", color: .purple, label: "²³⁵U"))
            }
        } else if mode == .fusion {
            for i in 0..<28 {
                let isD = i % 2 == 0
                nuclei.append(Nucleus(x: CGFloat.random(in: 40...(canvasSize.width - 40)), y: CGFloat.random(in: (topB + 20)...(topB + midH - 20)), vx: CGFloat.random(in: -45...45), vy: CGFloat.random(in: -45...45), r: isD ? 8.5 : 10, type: isD ? "D" : "T", color: isD ? .cyan : .pink, label: isD ? "²H" : "³H"))
            }
        } else {
            for _ in 0..<12 {
                nuclei.append(Nucleus(x: CGFloat.random(in: 32...76), y: CGFloat.random(in: (topB + 30)...(topB + midH - 30)), vx: 0, vy: 0, r: 10.5, type: "Ra", color: .green, label: "Ra"))
            }
        }
    }

    private func fireAction(at pt: CGPoint?) {
        let topB = canvasSize.height * 0.36, botB = canvasSize.height - 145
        if mode == .fission {
            let x = pt?.x ?? 16
            let y = pt?.y ?? (topB + botB) * 0.5
            let ang = pt != nil ? Double.random(in: 0...(2 * .pi)) : Double.random(in: -0.2...0.2)
            particles.append(RayParticle(x: x, y: y, vx: CGFloat(cos(ang) * 230), vy: CGFloat(sin(ang) * 230), kind: "n", r: 4, color: .cyan))
            FeedbackService.shared.playLightImpact()
        } else if mode == .fusion {
            for i in 0..<6 {
                let isD = i % 2 == 0
                nuclei.append(Nucleus(x: CGFloat.random(in: 40...(canvasSize.width - 40)), y: CGFloat.random(in: (topB + 30)...max(topB + 80, botB - 30)), vx: CGFloat.random(in: -70...70), vy: CGFloat.random(in: -70...70), r: isD ? 8.5 : 10, type: isD ? "D" : "T", color: isD ? .cyan : .pink, label: isD ? "²H" : "³H"))
            }
        } else {
            for _ in 0..<6 { spawnDecayRay() }
        }
    }

    private func spawnDecayRay() {
        let topB = canvasSize.height * 0.36, botB = canvasSize.height - 145
        let y = CGFloat.random(in: (topB + 32)...max(topB + 64, botB - 32))
        let r = Double.random(in: 0...1)
        let kind = r < 0.34 ? "alpha" : (r < 0.68 ? "beta" : "gamma")
        let speed: CGFloat = kind == "alpha" ? 150 : (kind == "beta" ? 280 : 420)
        let color: Color = kind == "alpha" ? .orange : (kind == "beta" ? .cyan : .purple)
        particles.append(RayParticle(x: 64, y: y, vx: speed, vy: CGFloat.random(in: -12...12), kind: kind, r: kind == "alpha" ? 5.2 : 3.2, color: color))
        eventsCount += 1
        totalMeV += (kind == "alpha" ? 4.8 : (kind == "beta" ? 0.6 : 1.3))
    }

    private func stepChamber(dt: Double, size: CGSize) {
        let topB = size.height * 0.36, botB = size.height - 145
        let rodXs = [size.width * 0.30, size.width * 0.50, size.width * 0.70]
        let rodBotY = topB + CGFloat(rodDepth) * (botB - topB)

        if mode == .fission {
            for i in nuclei.indices {
                nuclei[i].x += nuclei[i].vx * CGFloat(dt); nuclei[i].y += nuclei[i].vy * CGFloat(dt)
                if nuclei[i].x < 18 || nuclei[i].x > size.width - 18 { nuclei[i].vx *= -1 }
                if nuclei[i].y < topB + 14 || nuclei[i].y > botB - 14 { nuclei[i].vy *= -1 }
            }
            for i in stride(from: particles.count - 1, through: 0, by: -1) {
                particles[i].x += particles[i].vx * CGFloat(dt); particles[i].y += particles[i].vy * CGFloat(dt)
                let p = particles[i]
                if p.x < -10 || p.x > size.width + 10 || p.y < topB - 20 || p.y > botB + 20 { particles.remove(at: i); continue }
                if rodXs.contains(where: { abs(p.x - $0) < 8 && p.y <= rodBotY }) {
                    flashes.append(NuclearFlash(x: p.x, y: p.y, r: 8, alpha: 0.7, color: .gray))
                    particles.remove(at: i); continue
                }
                if let j = nuclei.firstIndex(where: { $0.type == "U235" && hypot($0.x - p.x, $0.y - p.y) < $0.r + p.r + 2 }) {
                    let u = nuclei.remove(at: j)
                    eventsCount += 1; totalMeV += 200.0
                    flashes.append(NuclearFlash(x: u.x, y: u.y, r: 36, alpha: 0.95, color: .cyan))
                    let ang = Double.random(in: 0...(2 * .pi))
                    nuclei.append(Nucleus(x: u.x, y: u.y, vx: CGFloat(cos(ang) * 70), vy: CGFloat(sin(ang) * 70), r: 8.5, type: "Ba", color: .green, label: "Ba"))
                    nuclei.append(Nucleus(x: u.x, y: u.y, vx: CGFloat(-cos(ang) * 85), vy: CGFloat(-sin(ang) * 85), r: 7.5, type: "Kr", color: .yellow, label: "Kr"))
                    if particles.count < 48 {
                        for _ in 0..<3 {
                            let na = Double.random(in: 0...(2 * .pi))
                            particles.append(RayParticle(x: u.x, y: u.y, vx: CGFloat(cos(na) * 235), vy: CGFloat(sin(na) * 235), kind: "n", r: 4, color: .cyan))
                        }
                    }
                    particles.remove(at: i)
                }
            }
        } else if mode == .fusion {
            let mult = CGFloat(0.5 + fusionTemp / 40.0)
            for i in nuclei.indices {
                nuclei[i].x += nuclei[i].vx * mult * CGFloat(dt); nuclei[i].y += nuclei[i].vy * mult * CGFloat(dt)
                if nuclei[i].x < 18 || nuclei[i].x > size.width - 18 { nuclei[i].vx *= -1 }
                if nuclei[i].y < topB + 14 || nuclei[i].y > botB - 14 { nuclei[i].vy *= -1 }
            }
            outer: for i in stride(from: nuclei.count - 1, through: 0, by: -1) where nuclei[i].type == "D" {
                for j in stride(from: nuclei.count - 1, through: 0, by: -1) where nuclei[j].type == "T" {
                    if hypot(nuclei[i].x - nuclei[j].x, nuclei[i].y - nuclei[j].y) < nuclei[i].r + nuclei[j].r + 3 {
                        if fusionTemp >= 100 {
                            let fx = (nuclei[i].x + nuclei[j].x) * 0.5, fy = (nuclei[i].y + nuclei[j].y) * 0.5
                            eventsCount += 1; totalMeV += 17.6
                            flashes.append(NuclearFlash(x: fx, y: fy, r: 44, alpha: 1.0, color: .yellow))
                            nuclei.remove(at: max(i, j)); nuclei.remove(at: min(i, j))
                            nuclei.append(Nucleus(x: fx, y: fy, vx: CGFloat.random(in: -30...30), vy: CGFloat.random(in: -30...30), r: 10.5, type: "He", color: .yellow, label: "⁴He"))
                            let na = Double.random(in: 0...(2 * .pi))
                            particles.append(RayParticle(x: fx, y: fy, vx: CGFloat(cos(na) * 320), vy: CGFloat(sin(na) * 320), kind: "n", r: 4, color: .white))
                            break outer
                        } else {
                            let tmp = nuclei[i].vx; nuclei[i].vx = nuclei[j].vx; nuclei[j].vx = tmp
                        }
                    }
                }
            }
            for i in stride(from: particles.count - 1, through: 0, by: -1) {
                particles[i].x += particles[i].vx * CGFloat(dt); particles[i].y += particles[i].vy * CGFloat(dt)
                if particles[i].x < -10 || particles[i].x > size.width + 10 || particles[i].y < topB - 20 || particles[i].y > botB + 20 { particles.remove(at: i) }
            }
        } else {
            if Double.random(in: 0...1) < dt * 7 { spawnDecayRay() }
            let wallX = size.width * 0.56
            for i in stride(from: particles.count - 1, through: 0, by: -1) {
                particles[i].x += particles[i].vx * CGFloat(dt); particles[i].y += particles[i].vy * CGFloat(dt)
                let p = particles[i]
                if shield != .none && abs(p.x - wallX) < 10 {
                    let blocked = (p.kind == "alpha") || (p.kind == "beta" && (shield == .aluminum || shield == .lead)) || (p.kind == "gamma" && shield == .lead && Double.random(in: 0...1) < 0.88)
                    if blocked {
                        flashes.append(NuclearFlash(x: wallX, y: p.y, r: 10, alpha: 0.8, color: p.color))
                        particles.remove(at: i); continue
                    }
                }
                if p.x > size.width + 15 { particles.remove(at: i) }
            }
        }

        for i in stride(from: flashes.count - 1, through: 0, by: -1) {
            flashes[i].r += CGFloat(90 * dt); flashes[i].alpha -= 2.4 * dt
            if flashes[i].alpha <= 0.02 { flashes.remove(at: i) }
        }
    }

    private func renderChamber(ctx: inout GraphicsContext, size: CGSize) {
        let topB = size.height * 0.36, botB = size.height - 145
        ctx.stroke(Path(CGRect(x: 10, y: topB, width: size.width - 20, height: botB - topB)), with: .color(.purple.opacity(0.24)), lineWidth: 1.5)

        if mode == .fission {
            let rodBotY = topB + CGFloat(rodDepth) * (botB - topB)
            for rx in [size.width * 0.30, size.width * 0.50, size.width * 0.70] {
                ctx.fill(Path(CGRect(x: rx - 5, y: topB, width: 10, height: rodBotY - topB)), with: .color(.gray.opacity(0.65)))
            }
        } else if mode == .decay && shield != .none {
            let wallX = size.width * 0.56
            let w: CGFloat = shield == .paper ? 4 : (shield == .aluminum ? 12 : 24)
            let c: Color = shield == .paper ? .white : (shield == .aluminum ? .gray : Color(white: 0.28))
            ctx.fill(Path(CGRect(x: wallX - w / 2, y: topB + 10, width: w, height: botB - topB - 20)), with: .color(c))
        }

        for nuc in nuclei {
            ctx.fill(Path(ellipseIn: CGRect(x: nuc.x - nuc.r, y: nuc.y - nuc.r, width: nuc.r * 2, height: nuc.r * 2)), with: .color(nuc.color))
            ctx.draw(Text(nuc.label).font(.system(size: 8.5, weight: .black)).foregroundColor(.black), at: CGPoint(x: nuc.x, y: nuc.y))
        }
        for p in particles {
            ctx.fill(Path(ellipseIn: CGRect(x: p.x - p.r, y: p.y - p.r, width: p.r * 2, height: p.r * 2)), with: .color(p.color))
        }
        for fl in flashes {
            let rect = CGRect(x: fl.x - fl.r, y: fl.y - fl.r, width: fl.r * 2, height: fl.r * 2)
            ctx.fill(Path(ellipseIn: rect), with: .radialGradient(Gradient(colors: [fl.color.opacity(fl.alpha), .clear]), center: CGPoint(x: fl.x, y: fl.y), startRadius: 1, endRadius: fl.r))
        }
    }
}
