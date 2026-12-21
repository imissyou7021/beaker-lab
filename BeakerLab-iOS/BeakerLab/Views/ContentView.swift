import SwiftUI

struct ContentView: View {
    @StateObject private var engine = FluidSimulationEngine()
    @StateObject private var motion = MotionService()

    @State private var selectedPage = 0 // 0 = Beaker, 1 = Lab Apparatus, 2 = Electrolytic Cell, 3 = Nuclear Physics
    @State private var showPicker = false
    @State private var showAirPanel = false
    @AppStorage("beakerlab_has_seen_guide_v1") private var hasSeenGuide = false
    @State private var showGuide = false
    @State private var guideStep = 0

    var body: some View {
        TabView(selection: $selectedPage) {
            beakerMainPage
                .tag(0)
            LabApparatusView(selectedPage: $selectedPage)
                .tag(1)
            ElectrolyticCellView(selectedPage: $selectedPage)
                .tag(2)
            NuclearPhysicsView(selectedPage: $selectedPage)
                .tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
    }

    private var beakerMainPage: some View {
        ZStack {
            // 1. Full-Screen Pure-Black Beaker Canvas
            BeakerCanvasView(engine: engine)

            // 2. Tap-to-Inspect Callout
            if let tip = engine.inspectCallout {
                VStack(spacing: 2) {
                    Text(tip.title)
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(.white)
                    Text(tip.subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2), lineWidth: 1))
                .cornerRadius(12)
                .position(
                    x: max(90, min(engine.viewportSize.width - 90, tip.x)),
                    y: max(140, min(engine.viewportSize.height - 50, tip.y - 36))
                )
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }

            // 3. Top Floating Control Bar, Air Composition Popover & Chemical Equation Banner
            VStack(spacing: 8) {
                topBar
                if showAirPanel {
                    airCompositionPanel
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                equationBannerView
                Spacer()
                if let toast = engine.toastMessage {
                    Text(toast)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(white: 0.14).opacity(0.92))
                        .clipShape(Capsule())
                        .padding(.bottom, 54)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 6)

            // 3.5 Prominent Right-Edge Swipe Hint Pill for Lab Apparatus Bench
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35)) { selectedPage = 1 }
                } label: {
                    VStack(spacing: 4) {
                        Text("‹‹").font(.system(size: 13, weight: .black))
                        Text("左\n滑\n器\n材\n台")
                            .font(.system(size: 13, weight: .heavy))
                            .multilineTextAlignment(.center)
                    }
                    .foregroundColor(.green)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 9)
                    .background(Color.green.opacity(0.22))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.green.opacity(0.65), lineWidth: 1.5)
                    )
                    .cornerRadius(16)
                    .shadow(color: .green.opacity(0.35), radius: 10)
                }
            }

            // 4. Bottom Left & Right Slide-Out Heating Coil Tabs (Large thumb-friendly buttons!)
            VStack {
                Spacer()
                HStack {
                    Button {
                        engine.setHeater(!engine.heaterOn, side: .left)
                    } label: {
                        Text("〰 加热")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(engine.heaterOn ? .white : Color(red: 0.12, green: 0.16, blue: 0.23))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(engine.heaterOn ? Color.orange : Color.black.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .shadow(color: engine.heaterOn ? .orange.opacity(0.5) : .clear, radius: 8)
                    }

                    Spacer()

                    Button {
                        engine.setHeater(!engine.heaterOn, side: .right)
                    } label: {
                        Text("加热 〰")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(engine.heaterOn ? .white : Color(red: 0.12, green: 0.16, blue: 0.23))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(engine.heaterOn ? Color.orange : Color.black.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .shadow(color: engine.heaterOn ? .orange.opacity(0.5) : .clear, radius: 8)
                    }
                }
                .padding(.bottom, 10)
            }
        }
        .sheet(isPresented: $showPicker) {
            ReagentPickerSheet(engine: engine)
        }
        .onAppear {
            motion.attach(to: engine)
            motion.start()
        }
        .onDisappear {
            motion.stop()
        }
    }

    // MARK: - Subviews
    private var topBar: some View {
        HStack(spacing: 6) {
            // Left: Clickable Temperature (shows Air Composition) + Shake + Clear
            HStack(spacing: 5) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showAirPanel.toggle() }
                } label: {
                    Text("🌡️ \(engine.temperatureDisplay)°C ▾")
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(engine.temperatureDisplay >= 38 ? .orange : Color(red: 0.06, green: 0.09, blue: 0.16))
                        .padding(.horizontal, 12)
                        .frame(height: 42)
                        .background(.regularMaterial)
                        .overlay(Capsule().stroke(engine.airComposition.isH2Explosive ? Color.cyan.opacity(0.8) : Color.black.opacity(0.12), lineWidth: 1.2))
                        .clipShape(Capsule())
                }

                Button("轻摇") { engine.triggerManualShake() }
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(.regularMaterial)
                    .clipShape(Capsule())

                Button("清空") { engine.clearBeaker() }
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(.red)
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(.regularMaterial)
                    .clipShape(Capsule())
            }

            Spacer()

            // Right: Match + Motion + Add (Large 42pt touch targets, no help clutter)
            HStack(spacing: 6) {
                Button { engine.toggleMatch() } label: {
                    Text("🔥")
                        .font(.system(size: 18))
                        .frame(width: 42, height: 42)
                        .background(engine.matchActive ? Color.orange.opacity(0.35) : Color.black.opacity(0.07))
                        .clipShape(Circle())
                }

                Button { motion.toggle() } label: {
                    Text("📱")
                        .font(.system(size: 18))
                        .frame(width: 42, height: 42)
                        .background(motion.isEnabled ? Color.cyan.opacity(0.28) : Color.black.opacity(0.07))
                        .clipShape(Circle())
                }

                Button { showPicker = true } label: {
                    Text("＋ 添加")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 15)
                        .frame(height: 42)
                        .background(Color.blue)
                        .clipShape(Capsule())
                }
            }
        }
    }

    private var airCompositionPanel: some View {
        let inv = engine.inventory
        return ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("杯内物质清单 (mol)")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.16))
                    Spacer()
                    Button {
                        engine.isAdiabatic.toggle()
                        engine.showToast(engine.isAdiabatic ? "已切换为「绝热模式」：不向外界散热" : "已切换为「自然散热」：与 25°C 室温缓慢热交换")
                    } label: {
                        Text(engine.isAdiabatic ? "🔒 绝热模式 · 切散热" : "🌬️ 自然散热 · 切绝热")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(engine.isAdiabatic ? .orange : .blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background((engine.isAdiabatic ? Color.orange : Color.blue).opacity(0.14))
                            .clipShape(Capsule())
                    }
                }

                if engine.airComposition.isH2Explosive {
                    Text("⚡ H₂ 已达爆炸极限 (4%~74%)，划火柴即可引爆！")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(Color.orange.opacity(0.2))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.orange.opacity(0.5), lineWidth: 1))
                        .cornerRadius(8)
                }

                if !inv.gases.isEmpty {
                    Text("气体 (g) · 摩尔 / 体积 / 体积占比").font(.system(size: 10.5, weight: .bold)).foregroundColor(.gray).padding(.top, 2)
                    ForEach(inv.gases) { item in substanceRow(item) }
                }
                if !inv.liquids.isEmpty {
                    Text("液体与溶质 (l / aq) · 摩尔 & 质量").font(.system(size: 10.5, weight: .bold)).foregroundColor(.gray).padding(.top, 4)
                    ForEach(inv.liquids) { item in substanceRow(item) }
                }
                if !inv.solids.isEmpty {
                    Text("固体 (s) · 摩尔 & 质量").font(.system(size: 10.5, weight: .bold)).foregroundColor(.gray).padding(.top, 4)
                    ForEach(inv.solids) { item in substanceRow(item) }
                }
            }
        }
        .frame(maxHeight: 280)
        .padding(12)
        .background(Color(red: 0.05, green: 0.07, blue: 0.11).opacity(0.92))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.16), lineWidth: 1))
        .cornerRadius(16)
    }

    private func substanceRow(_ item: SubstanceEntry) -> some View {
        let molText = item.moles >= 1 ? String(format: "%.2f mol", item.moles) : String(format: "%.3f mol", item.moles)
        return HStack(spacing: 7) {
            Text(item.formula)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundColor(.white.opacity(0.86))
                .frame(width: 72, alignment: .leading)
                .lineLimit(1)
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule().fill(item.color).frame(width: g.size.width * min(1, item.barRatio))
                }
            }
            .frame(height: 5)
            Text("\(molText) · \(item.secondaryText)")
                .font(.system(size: 10, weight: .bold).monospacedDigit())
                .foregroundColor(.white)
                .frame(width: 152, alignment: .trailing)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var equationBannerView: some View {
        if let banner = engine.equationBanner {
            VStack(spacing: 4) {
                Text(banner.badgeText)
                    .font(.system(size: 10.5, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(badgeColor(for: banner.badgeStyle).opacity(0.24))
                    .foregroundColor(badgeColor(for: banner.badgeStyle))
                    .clipShape(Capsule())

                ChemEquationText(raw: banner.equation, fontSize: 17, color: Color(red: 0.06, green: 0.09, blue: 0.16))

                Text(banner.phenomenon)
                    .font(.system(size: 12.5))
                    .foregroundColor(Color(red: 0.28, green: 0.33, blue: 0.41))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.regularMaterial)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(0.10), lineWidth: 1))
            .cornerRadius(16)
        } else {
            EmptyView()
        }
    }

    private func badgeColor(for style: ReactionBadgeStyle) -> Color {
        switch style {
        case .reacting: return .cyan
        case .passivated, .exhausted: return .yellow
        case .done: return .green
        case .fire: return .orange
        case .none: return .gray
        }
    }

    // MARK: - 4-Step Onboarding
    private let guideItems: [(icon: String, title: String, desc: String)] = [
        ("📱", "整个手机就是一个烧杯", "全屏纯黑背景就是你的玻璃烧杯，倾斜或摇晃手机，液体和金属小圆粒会随体感一起晃动；手指滑过液面可直接拨动液体！"),
        ("💧", "添加溶液与金属小圆粒", "点击右上角「＋ 添加」（A–Z 排序），杯中呈现物质真实形态，不贴杂乱标签；轻点任意物质可查看它是谁及剩余比例。"),
        ("🔥", "火柴点火与底部滑出加热丝", "点右上角「🔥」可拖动火柴点燃氢气（爆鸣！）或金属粒；在底部左右边缘向内滑动即可滑出通红加热丝升温沸腾！"),
        ("⚗️", "顶部同步显示化学方程式", "所有置换、产气、加热解除钝化与燃烧反应都会在顶部实时展示配平后的化学方程式。开始实验吧！")
    ]

    private var onboardingOverlay: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    HStack(spacing: 6) {
                        ForEach(0..<guideItems.count, id: \.self) { idx in
                            Capsule()
                                .fill(idx == guideStep ? Color.cyan : Color.white.opacity(0.25))
                                .frame(width: idx == guideStep ? 20 : 7, height: 7)
                        }
                    }
                    Spacer()
                    Button("跳过") {
                        hasSeenGuide = true
                        showGuide = false
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gray)
                }

                Text(guideItems[guideStep].icon).font(.system(size: 30))
                Text(guideItems[guideStep].title).font(.title3.bold()).foregroundColor(.white)
                Text(guideItems[guideStep].desc).font(.subheadline).foregroundColor(.white.opacity(0.8)).lineSpacing(3)

                HStack(spacing: 10) {
                    if guideStep == guideItems.count - 1 {
                        Button("演示 Fe+CuSO₄") {
                            hasSeenGuide = true
                            showGuide = false
                            engine.clearBeaker(silent: true)
                            engine.addSolution("CuSO4")
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                engine.addMetal("Fe")
                            }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background(Color.cyan.opacity(0.16))
                        .cornerRadius(12)
                    }

                    Button(guideStep == guideItems.count - 1 ? "开始实验" : "下一步") {
                        if guideStep < guideItems.count - 1 {
                            guideStep += 1
                        } else {
                            hasSeenGuide = true
                            showGuide = false
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.cyan.opacity(0.9))
                    .cornerRadius(12)
                }
                .padding(.top, 6)
            }
            .padding(20)
            .background(Color(red: 0.08, green: 0.10, blue: 0.14))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.14), lineWidth: 1))
            .cornerRadius(22)
            .padding(.horizontal, 18)
            .padding(.bottom, 26)
        }
    }
}
