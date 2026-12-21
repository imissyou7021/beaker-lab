import SwiftUI

/// Upgraded Interactive Flame Test Optical Dark-Hood Lab (焰色反应光学暗箱).
/// Features 12 elements with real emission spectral lines (400–780 nm), metallic Bunsen burner
/// with turquoise inner reduction cone, glowing platinum wire loop, and a draggable
/// physical Cobalt Blue Glass optical filter lens (蓝色钴玻璃滤光镜片) with split-screen comparison.
struct FlameTestView: View {
    @Environment(\.dismiss) private var dismiss

    struct SpectralLine: Identifiable {
        let nm: Double
        let color: Color
        var id: Double { nm }
    }

    struct FlameElement: Identifiable {
        let id: String
        let sym: String
        let salt: String
        let name: String
        let colorName: String
        let cobaltName: String
        // Naked-eye flame colors
        let outer: Color
        let mid: Color
        let core: Color
        // True optically filtered flame colors THROUGH Cobalt Blue Glass (absorbs 540–630 nm yellow-orange)
        let cobOuter: Color
        let cobMid: Color
        let cobCore: Color
        let cobScale: CGFloat
        let cobAlpha: Double
        let lambda: String
        let lines: [SpectralLine]
        let note: String
        let cobaltNote: String
    }

    private let elements: [FlameElement] = [
        FlameElement(
            id: "Na", sym: "Na", salt: "NaCl", name: "钠",
            colorName: "明亮黄色", cobaltName: "黄光被滤除(无焰)",
            outer: Color(red: 0.92, green: 0.35, blue: 0.05),
            mid: Color(red: 0.98, green: 0.80, blue: 0.08),
            core: Color(red: 1.0, green: 0.98, blue: 0.76),
            cobOuter: Color(red: 0.09, green: 0.15, blue: 0.33),
            cobMid: Color(red: 0.12, green: 0.23, blue: 0.54),
            cobCore: Color(red: 0.23, green: 0.51, blue: 0.96),
            cobScale: 0.36, cobAlpha: 0.28,
            lambda: "589.0 / 589.6 nm",
            lines: [SpectralLine(nm: 589, color: .yellow)],
            note: "钠的 589 nm D 双线黄光极强！开启「蓝色钴玻璃」后，Co²⁺ 精准吸收黄光，镜片内黄焰瞬间消失！",
            cobaltNote: "✅ 钴玻璃生效中：589 nm 强黄光已被完全吸收阻挡，镜片内无紫色火焰（证明不含 K⁺）！"
        ),
        FlameElement(
            id: "K", sym: "K", salt: "KCl(含微量Na⁺)", name: "钾",
            colorName: "浅紫色(裸眼呈黄)", cobaltName: "纯正浅紫色！",
            // REAL CHEMISTRY: Trace Na+ masks naked-eye K flame with bright yellow glare!
            outer: Color(red: 0.85, green: 0.47, blue: 0.02),
            mid: Color(red: 0.98, green: 0.75, blue: 0.14),
            core: Color(red: 1.0, green: 0.94, blue: 0.54),
            // Through Cobalt Blue Glass: yellow absorbed -> vivid lilac-violet K flame revealed!
            cobOuter: Color(red: 0.42, green: 0.13, blue: 0.66),
            cobMid: Color(red: 0.75, green: 0.52, blue: 0.99),
            cobCore: Color(red: 0.96, green: 0.82, blue: 1.0),
            cobScale: 1.0, cobAlpha: 0.96,
            lambda: "404.4 / 766.5 nm",
            lines: [
                SpectralLine(nm: 404, color: .purple),
                SpectralLine(nm: 589, color: .yellow),
                SpectralLine(nm: 766, color: .pink)
            ],
            note: "⚠️ 高考必考：钾盐常混有微量钠杂质，裸眼被刺眼黄光掩盖（呈亮黄色）！请点开「蓝色钴玻璃」滤去黄光！",
            cobaltNote: "🎯 钴玻璃揭秘成功！微量 Na⁺ 黄光被滤除，镜片内显现出 K⁺ 真实的浅紫色！（可点“半遮对比”或拖动镜片）"
        ),
        FlameElement(
            id: "Li", sym: "Li", salt: "LiCl", name: "锂",
            colorName: "紫红色", cobaltName: "深紫红色",
            outer: Color(red: 0.62, green: 0.07, blue: 0.22),
            mid: Color(red: 0.96, green: 0.25, blue: 0.37),
            core: Color(red: 1.0, green: 0.89, blue: 0.90),
            cobOuter: Color(red: 0.44, green: 0.10, blue: 0.46),
            cobMid: Color(red: 0.88, green: 0.11, blue: 0.28),
            cobCore: Color(red: 0.98, green: 0.81, blue: 0.91),
            cobScale: 0.92, cobAlpha: 0.88,
            lambda: "670.8 nm",
            lines: [SpectralLine(nm: 610, color: .orange), SpectralLine(nm: 671, color: .pink)],
            note: "锂盐灼烧呈绚丽紫红色（洋红），671 nm 长波红光可透过钴玻璃。",
            cobaltNote: "透过钴玻璃：610 nm 橙红被削弱，671 nm 深红谱线顺利透过呈深紫红色。"
        ),
        FlameElement(
            id: "Ca", sym: "Ca", salt: "CaCl₂", name: "钙",
            colorName: "砖红色", cobaltName: "暗绿灰色",
            outer: Color(red: 0.60, green: 0.20, blue: 0.07),
            mid: Color(red: 0.98, green: 0.57, blue: 0.24),
            core: Color(red: 1.0, green: 0.93, blue: 0.84),
            cobOuter: Color(red: 0.12, green: 0.23, blue: 0.37),
            cobMid: Color(red: 0.39, green: 0.45, blue: 0.55),
            cobCore: Color(red: 0.80, green: 0.84, blue: 0.88),
            cobScale: 0.65, cobAlpha: 0.48,
            lambda: "622 / 553 nm",
            lines: [SpectralLine(nm: 423, color: .indigo), SpectralLine(nm: 553, color: .green), SpectralLine(nm: 622, color: .orange)],
            note: "钙盐灼烧呈温暖的砖红色火焰。",
            cobaltNote: "透过钴玻璃：622 nm 橙红主光被强烈吸收，火焰显著变暗呈灰绿色！"
        ),
        FlameElement(
            id: "Sr", sym: "Sr", salt: "SrCl₂", name: "锶",
            colorName: "洋红色", cobaltName: "紫洋红色",
            outer: Color(red: 0.50, green: 0.11, blue: 0.11),
            mid: Color(red: 0.94, green: 0.27, blue: 0.27),
            core: Color(red: 1.0, green: 0.89, blue: 0.89),
            cobOuter: Color(red: 0.35, green: 0.11, blue: 0.53),
            cobMid: Color(red: 0.86, green: 0.15, blue: 0.47),
            cobCore: Color(red: 0.99, green: 0.91, blue: 0.95),
            cobScale: 0.90, cobAlpha: 0.88,
            lambda: "650 / 687 nm",
            lines: [SpectralLine(nm: 461, color: .cyan), SpectralLine(nm: 650, color: .red), SpectralLine(nm: 687, color: .red)],
            note: "锶盐呈现深邃耀眼的洋红色（红色烟花核心发光元素）。",
            cobaltNote: "透过钴玻璃：长波红光与 461 nm 蓝光共同透过，呈紫洋红色。"
        ),
        FlameElement(
            id: "Ba", sym: "Ba", salt: "BaCl₂", name: "钡",
            colorName: "黄绿色", cobaltName: "蓝绿色",
            outer: Color(red: 0.25, green: 0.38, blue: 0.07),
            mid: Color(red: 0.64, green: 0.90, blue: 0.21),
            core: Color(red: 0.93, green: 0.99, blue: 0.80),
            cobOuter: Color(red: 0.06, green: 0.46, blue: 0.43),
            cobMid: Color(red: 0.18, green: 0.83, blue: 0.75),
            cobCore: Color(red: 0.80, green: 0.98, blue: 0.95),
            cobScale: 0.85, cobAlpha: 0.82,
            lambda: "524 / 554 nm",
            lines: [SpectralLine(nm: 514, color: .mint), SpectralLine(nm: 524, color: .green), SpectralLine(nm: 554, color: .yellow)],
            note: "钡盐灼烧呈独特黄绿色火焰（绿色烟花核心元素）。",
            cobaltNote: "透过钴玻璃：黄绿分量被滤除，514–524 nm 绿光透过转为清澈蓝绿色！"
        ),
        FlameElement(
            id: "Cu", sym: "Cu", salt: "CuCl₂", name: "铜",
            colorName: "翠绿色", cobaltName: "青蓝色",
            outer: Color(red: 0.02, green: 0.37, blue: 0.27),
            mid: Color(red: 0.06, green: 0.73, blue: 0.51),
            core: Color(red: 0.65, green: 0.95, blue: 0.82),
            cobOuter: Color(red: 0.01, green: 0.41, blue: 0.63),
            cobMid: Color(red: 0.02, green: 0.71, blue: 0.83),
            cobCore: Color(red: 0.81, green: 0.98, blue: 1.0),
            cobScale: 0.94, cobAlpha: 0.90,
            lambda: "510 / 428 nm",
            lines: [SpectralLine(nm: 428, color: .cyan), SpectralLine(nm: 510, color: .mint)],
            note: "铜盐灼烧呈极为绚丽的翠绿色火焰。",
            cobaltNote: "透过钴玻璃：短波蓝绿光高透过率通过，呈冷艳青蓝色。"
        ),
        FlameElement(
            id: "Rb", sym: "Rb", salt: "RbCl", name: "铷",
            colorName: "深紫红色", cobaltName: "亮紫罗兰",
            outer: Color(red: 0.44, green: 0.10, blue: 0.46),
            mid: Color(red: 0.85, green: 0.27, blue: 0.94),
            core: Color(red: 0.98, green: 0.91, blue: 1.0),
            cobOuter: Color(red: 0.35, green: 0.11, blue: 0.53),
            cobMid: Color(red: 0.75, green: 0.52, blue: 0.99),
            cobCore: Color(red: 0.96, green: 0.82, blue: 1.0),
            cobScale: 0.96, cobAlpha: 0.94,
            lambda: "420 / 780 nm",
            lines: [SpectralLine(nm: 420, color: .purple), SpectralLine(nm: 780, color: .pink)],
            note: "碱金属铷灼烧呈深紫红色。",
            cobaltNote: "透过钴玻璃：420 nm 紫光与 780 nm 深红完全透过，紫罗兰色更纯净。"
        ),
        FlameElement(
            id: "Cs", sym: "Cs", salt: "CsCl", name: "铯",
            colorName: "紫蓝色", cobaltName: "宝石蓝色",
            outer: Color(red: 0.19, green: 0.18, blue: 0.51),
            mid: Color(red: 0.51, green: 0.55, blue: 0.97),
            core: Color(red: 0.88, green: 0.91, blue: 1.0),
            cobOuter: Color(red: 0.12, green: 0.23, blue: 0.54),
            cobMid: Color(red: 0.38, green: 0.65, blue: 0.98),
            cobCore: Color(red: 0.86, green: 0.92, blue: 1.0),
            cobScale: 0.98, cobAlpha: 0.95,
            lambda: "455.5 nm",
            lines: [SpectralLine(nm: 455, color: .indigo), SpectralLine(nm: 459, color: .cyan)],
            note: "碱金属铯呈现迷人紫蓝色。",
            cobaltNote: "透过钴玻璃：455 nm 蓝紫双线处于最高透光区，呈明亮宝石蓝。"
        ),
        FlameElement(
            id: "B", sym: "B", salt: "H₃BO₃", name: "硼",
            colorName: "亮苹果绿", cobaltName: "青绿色",
            outer: Color(red: 0.08, green: 0.33, blue: 0.18),
            mid: Color(red: 0.13, green: 0.77, blue: 0.37),
            core: Color(red: 0.86, green: 0.99, blue: 0.91),
            cobOuter: Color(red: 0.07, green: 0.37, blue: 0.35),
            cobMid: Color(red: 0.08, green: 0.72, blue: 0.65),
            cobCore: Color(red: 0.80, green: 0.98, blue: 0.95),
            cobScale: 0.88, cobAlpha: 0.86,
            lambda: "518 / 546 nm",
            lines: [SpectralLine(nm: 518, color: .green), SpectralLine(nm: 546, color: .mint)],
            note: "硼酸盐燃烧呈清澈明亮的苹果绿色火焰。",
            cobaltNote: "透过钴玻璃：518 nm 绿光透过呈青绿色。"
        ),
        FlameElement(
            id: "Pb", sym: "Pb", salt: "Pb(NO₃)₂", name: "铅",
            colorName: "淡蓝白色", cobaltName: "深蓝色",
            outer: Color(red: 0.12, green: 0.25, blue: 0.69),
            mid: Color(red: 0.38, green: 0.65, blue: 0.98),
            core: .white,
            cobOuter: Color(red: 0.12, green: 0.23, blue: 0.54),
            cobMid: Color(red: 0.23, green: 0.51, blue: 0.96),
            cobCore: Color(red: 0.86, green: 0.92, blue: 1.0),
            cobScale: 0.95, cobAlpha: 0.92,
            lambda: "405.8 nm",
            lines: [SpectralLine(nm: 406, color: .blue)],
            note: "铅盐在高温火焰中发出淡蓝白色焰色。",
            cobaltNote: "透过钴玻璃：405.8 nm 蓝紫光完全透过。"
        ),
        FlameElement(
            id: "Fe", sym: "Fe", salt: "洁净铁丝", name: "铁",
            colorName: "无焰色", cobaltName: "无焰色",
            outer: Color(red: 0.01, green: 0.41, blue: 0.63),
            mid: Color(red: 0.22, green: 0.74, blue: 0.97),
            core: Color(red: 0.88, green: 0.95, blue: 1.0),
            cobOuter: Color(red: 0.12, green: 0.23, blue: 0.54),
            cobMid: Color(red: 0.15, green: 0.39, blue: 0.92),
            cobCore: Color(red: 0.58, green: 0.77, blue: 0.99),
            cobScale: 0.72, cobAlpha: 0.55,
            lambda: "无特征焰色",
            lines: [],
            note: "铁（及铂 Pt）无特征焰色，因此实验室常用铂丝或洁净无锈铁丝蘸取样品！",
            cobaltNote: "透过钴玻璃：仅见本生灯暗蓝色微弱底焰。"
        )
    ]

    @State private var selected: FlameElement? = nil
    @State private var cobaltGlass: Bool = false
    @State private var lensXNorm: CGFloat = 0.48 // Draggable horizontal position (0.48 = centered, 0.63 = half-split!)
    @State private var wireInFlame: Bool = true  // Move platinum wire in/out of flame -> flame color changes live!

    private let gridCols = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)

    var body: some View {
        VStack(spacing: 8) {
            // Top Header
            HStack {
                Text("🌈 焰色反应光学暗箱")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                Spacer()
                Button("返回烧杯") { dismiss() }
                    .font(.system(size: 13, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.08))
                    .clipShape(Capsule())
            }

            // Info & Emission Spectrum Card
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(selected.map { "\($0.sym)（\($0.salt)）：\(cobaltGlass ? $0.cobaltName : $0.colorName)" } ?? "本生灯基准焰")
                        .font(.system(size: 14, weight: .heavy))
                    Spacer()
                    Text(selected.map { "λ ≈ \($0.lambda)" } ?? "")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(.blue)
                }

                // 400 - 780 nm Emission Spectrum Strip
                HStack(spacing: 6) {
                    Text("光谱 400nm")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(.gray)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(Color(red: 0.08, green: 0.10, blue: 0.16))
                            if let el = selected {
                                ForEach(el.lines) { ln in
                                    let x = CGFloat((ln.nm - 400.0) / 380.0) * geo.size.width
                                    let blocked = cobaltGlass && ln.nm >= 540 && ln.nm <= 630
                                    Rectangle()
                                        .fill(ln.color)
                                        .frame(width: 2.5, height: 12)
                                        .opacity(blocked ? 0.12 : 1.0)
                                        .offset(x: max(2, min(geo.size.width - 4, x)))
                                }
                            }
                            if cobaltGlass {
                                let startX = CGFloat((540.0 - 400.0) / 380.0) * geo.size.width
                                let bandW = CGFloat((630.0 - 540.0) / 380.0) * geo.size.width
                                ZStack {
                                    Rectangle()
                                        .fill(Color.blue.opacity(0.65))
                                    Text("Co²⁺滤黄")
                                        .font(.system(size: 7.5, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .frame(width: bandW, height: 12)
                                .offset(x: startX)
                            }
                        }
                    }
                    .frame(height: 12)
                    Text("780nm")
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundColor(.gray)
                }
            }
            .padding(10)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.black.opacity(0.1), lineWidth: 1))
            .cornerRadius(14)

            // 60FPS Dark Optical Chamber + Draggable Physical Cobalt Blue Glass Filter Lens
            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    TimelineView(.animation) { timeline in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        Canvas { ctx, size in
                            renderOpticalStage(ctx: &ctx, size: size, t: t)
                        }
                    }
                    .background(
                        RadialGradient(
                            colors: [Color(red: 0.09, green: 0.13, blue: 0.22), Color(red: 0.03, green: 0.04, blue: 0.08)],
                            center: UnitPoint(x: 0.5, y: 0.68),
                            startRadius: 12,
                            endRadius: 240
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.black.opacity(0.25), lineWidth: 1.5))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                guard cobaltGlass else { return }
                                let nx = val.location.x / max(1, geo.size.width)
                                lensXNorm = max(0.14, min(0.86, nx))
                            }
                    )
                }
            }
            .frame(maxHeight: .infinity)

            // Action Buttons
            HStack(spacing: 6) {
                Button(wireInFlame ? "🥢 移出铂丝" : "🥢 伸入火焰") {
                    withAnimation(.spring(response: 0.3)) { wireInFlame.toggle() }
                    FeedbackService.shared.playSelectionHaptic()
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(wireInFlame ? .primary : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(wireInFlame ? Color.white : Color.orange)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.14), lineWidth: 1))
                .cornerRadius(12)

                Button("🧪 盐酸洗净") {
                    selected = nil
                    FeedbackService.shared.playLightImpact()
                }
                .font(.system(size: 12, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(Color.white)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.14), lineWidth: 1))
                .cornerRadius(12)

                Button(cobaltGlass ? "🔵 钴玻璃：已开启" : "🔵 蓝色钴玻璃：关") {
                    withAnimation(.spring(response: 0.3)) {
                        cobaltGlass.toggle()
                        if cobaltGlass { lensXNorm = 0.48 }
                    }
                    FeedbackService.shared.playSelectionHaptic()
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(cobaltGlass ? .white : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(cobaltGlass ? Color.blue : Color.white)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.14), lineWidth: 1))
                .cornerRadius(12)

                if cobaltGlass {
                    Button("🌗 半遮对比") {
                        withAnimation(.spring(response: 0.3)) {
                            lensXNorm = abs(lensXNorm - 0.63) < 0.05 ? 0.48 : 0.63
                        }
                        FeedbackService.shared.playSelectionHaptic()
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(abs(lensXNorm - 0.63) < 0.05 ? .white : .blue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 9)
                    .background(abs(lensXNorm - 0.63) < 0.05 ? Color.indigo : Color.blue.opacity(0.12))
                    .cornerRadius(12)
                }
            }

            // 12-Element Grid
            LazyVGrid(columns: gridCols, spacing: 6) {
                ForEach(elements) { el in
                    Button {
                        selected = el
                        FeedbackService.shared.playSelectionHaptic()
                    } label: {
                        VStack(spacing: 2) {
                            Capsule()
                                .fill(cobaltGlass ? el.cobMid : el.mid)
                                .frame(width: 18, height: 8)
                                .overlay(Capsule().stroke(Color.black.opacity(0.2), lineWidth: 0.8))
                            Text("\(el.sym) · \(el.name)")
                                .font(.system(size: 12.5, weight: .heavy))
                                .foregroundColor(.primary)
                            Text(cobaltGlass ? el.cobaltName : el.colorName)
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(selected?.id == el.id ? Color.blue.opacity(0.12) : Color.white)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected?.id == el.id ? Color.blue : Color.black.opacity(0.1), lineWidth: 1.5))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .background(Color(red: 0.97, green: 0.98, blue: 0.99))
        .onAppear {
            if selected == nil { selected = elements[1] } // Default K so user immediately sees Cobalt Glass effect!
        }
    }

    private func drawBurnerAndPlume(ctx: inout GraphicsContext, size: CGSize, t: Double, throughCobalt: Bool) {
        let cx = size.width * 0.48
        let baseY = size.height - 16
        let nozzleY = baseY - 56
        let sway = CGFloat(sin(t * 7.2) * 4.8 + cos(t * 11.5) * 2.2)

        // Metallic Bunsen Burner
        ctx.fill(Path(CGRect(x: cx - 30, y: baseY - 11, width: 60, height: 11)), with: .color(Color(white: 0.25)))
        ctx.fill(Path(CGRect(x: cx - 9, y: nozzleY, width: 18, height: 45)), with: .color(Color(white: 0.52)))
        ctx.fill(Path(CGRect(x: cx - 12, y: baseY - 25, width: 24, height: 9)), with: .color(.orange.opacity(0.75)))
        ctx.fill(Path(CGRect(x: cx - 12, y: nozzleY - 5, width: 24, height: 6)), with: .color(Color(white: 0.30)))

        var outerC: Color = Color(red: 0.01, green: 0.41, blue: 0.63)
        var midC: Color = .cyan
        var coreC: Color = .white
        var scale: CGFloat = 0.70
        var alpha: Double = throughCobalt ? 0.55 : 0.80

        if let el = selected, wireInFlame {
            if throughCobalt {
                outerC = el.cobOuter; midC = el.cobMid; coreC = el.cobCore
                scale = el.cobScale; alpha = el.cobAlpha
            } else {
                outerC = el.outer; midC = el.mid; coreC = el.core
                scale = 1.02; alpha = el.id == "Fe" ? 0.76 : 0.96
            }
        }

        let fh: CGFloat = 142 * scale + CGFloat(sin(t * 10.5) * 6.5)
        let fw: CGFloat = (selected != nil ? 40 : 24) * (throughCobalt ? max(0.58, scale) : 1.0)

        // Atmospheric bloom
        let bloomRect = CGRect(x: cx - fh * 0.85, y: nozzleY - fh * 1.3, width: fh * 1.7, height: fh * 1.7)
        ctx.fill(Path(ellipseIn: bloomRect), with: .color(midC.opacity(0.18 * alpha)))

        func drawTear(w: CGFloat, h: CGFloat, s: CGFloat, color: Color, op: Double) {
            var p = Path()
            p.move(to: CGPoint(x: cx - w * 0.30, y: nozzleY - 3))
            p.addCurve(to: CGPoint(x: cx + s, y: nozzleY - h),
                       control1: CGPoint(x: cx - w, y: nozzleY - h * 0.32),
                       control2: CGPoint(x: cx - w * 0.62 + s * 0.5, y: nozzleY - h * 0.76))
            p.addCurve(to: CGPoint(x: cx + w * 0.30, y: nozzleY - 3),
                       control1: CGPoint(x: cx + w * 0.62 + s * 0.5, y: nozzleY - h * 0.76),
                       control2: CGPoint(x: cx + w, y: nozzleY - h * 0.32))
            p.closeSubpath()
            ctx.fill(p, with: .color(color.opacity(op * alpha)))
        }

        drawTear(w: fw, h: fh, s: sway, color: outerC, op: 0.88)
        drawTear(w: fw * 0.62, h: fh * 0.80, s: sway * 0.7, color: midC, op: 0.95)
        if !throughCobalt || alpha > 0.45 {
            drawTear(w: fw * 0.26, h: fh * 0.52, s: sway * 0.35, color: coreC, op: 0.88)
        }
        // Bunsen inner turquoise reduction cone
        drawTear(w: 8, h: 32, s: sway * 0.08, color: .cyan, op: 0.85)

        // Glowing Platinum wire loop & glass handle (moves out when wireInFlame == false!)
        let offsetOut: CGFloat = wireInFlame ? 0 : 92
        let loopX = cx + 3 + offsetOut
        let loopY = nozzleY - 45 + (wireInFlame ? 0 : 10)
        var wire = Path()
        wire.move(to: CGPoint(x: loopX + 6, y: loopY))
        wire.addLine(to: CGPoint(x: loopX + 64, y: loopY + 18))
        ctx.stroke(wire, with: .color(.white.opacity(0.8)), lineWidth: 2.0)
        ctx.stroke(Path(ellipseIn: CGRect(x: loopX - 5.5, y: loopY - 5.5, width: 11, height: 11)),
                   with: .color(wireInFlame ? .orange : .gray), lineWidth: 2.4)
        var rod = Path()
        rod.move(to: CGPoint(x: loopX + 64, y: loopY + 18))
        rod.addLine(to: CGPoint(x: size.width + 12, y: loopY + 38))
        ctx.stroke(rod, with: .color(.white.opacity(0.55)), lineWidth: 7)
    }

    private func renderOpticalStage(ctx: inout GraphicsContext, size: CGSize, t: Double) {
        // Pass 1: Naked-eye unfiltered burner & flame
        drawBurnerAndPlume(ctx: &ctx, size: size, t: t, throughCobalt: false)

        // Pass 2: Clipped Optical Cobalt Blue Glass Filter Plate
        guard cobaltGlass else { return }
        let lensW = min(180, size.width * 0.50)
        let lensH = min(166, size.height - 38)
        let lensCX = max(lensW * 0.35, min(size.width - lensW * 0.35, lensXNorm * size.width))
        let lensRect = CGRect(x: lensCX - lensW * 0.5, y: max(28, size.height - 72 - lensH + 22), width: lensW, height: lensH)
        let lensPath = Path(roundedRect: lensRect, cornerRadius: 16)

        ctx.drawLayer { layerCtx in
            layerCtx.clip(to: lensPath)
            layerCtx.fill(Path(lensRect), with: .color(Color(red: 0.04, green: 0.08, blue: 0.20)))
            var inner = layerCtx
            drawBurnerAndPlume(ctx: &inner, size: size, t: t, throughCobalt: true)
            layerCtx.fill(Path(lensRect), with: .color(Color.blue.opacity(0.14)))
        }

        // Beveled lens frame & handle
        ctx.stroke(lensPath, with: .color(Color(red: 0.38, green: 0.65, blue: 0.98)), lineWidth: 2.5)
        let tabRect = CGRect(x: lensCX - 58, y: lensRect.maxY - 10, width: 116, height: 20)
        ctx.fill(Path(roundedRect: tabRect, cornerRadius: 10), with: .color(Color(red: 0.12, green: 0.23, blue: 0.54)))
        ctx.stroke(Path(roundedRect: tabRect, cornerRadius: 10), with: .color(.cyan.opacity(0.7)), lineWidth: 1)
    }
}
