import SwiftUI

/// Native iOS Reagent Picker Sheet with authentic miniature lab bottles & 3D metallic pellet visuals (sorted A-Z).
struct ReagentPickerSheet: View {
    @ObservedObject var engine: FluidSimulationEngine
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: Int = 0 // 0 = Periodic Table, 1 = Solutions, 2 = Solids, 3 = Gases, 4 = Presets
    @State private var searchText: String = ""
    @State private var showFlameTest: Bool = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    private let presetColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 2)

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Picker("试剂分类", selection: $selectedTab) {
                    Text("周期表").tag(0)
                    Text("溶液").tag(1)
                    Text("化合物").tag(2)
                    Text("气体").tag(3)
                    Text("实验").tag(4)
                }
                .pickerStyle(.segmented)

                Button("收起") { dismiss() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.secondary)
                    .padding(.leading, 6)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            TextField("🔍 搜索元素、化学式或中文名…", text: $searchText)
                .font(.system(size: 13))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)
                .foregroundColor(.white)
                .padding(.horizontal, 14)

            ScrollView {
                if selectedTab == 0 && searchText.trimmingCharacters(in: .whitespaces).isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🧪 左右滑动浏览元素周期表 · 点击任意元素以真实物态(固/液/气)加入")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                            .padding(.horizontal, 16)
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyVGrid(columns: Array(repeating: GridItem(.fixed(48), spacing: 5), count: 10), spacing: 5) {
                                ForEach(ChemistryCatalog.periodicElements) { el in
                                    Button {
                                        switch el.action {
                                        case .metal: engine.addMetal(el.refId)
                                        case .solution: engine.addSolution(el.refId)
                                        case .gas: engine.addGas(el.refId)
                                        }
                                    } label: {
                                        VStack(spacing: 1) {
                                            HStack {
                                                Text("\(el.z)").font(.system(size: 8.5)).foregroundColor(.white.opacity(0.65))
                                                Spacer()
                                                Text(el.stateLabel).font(.system(size: 8, weight: .bold)).foregroundColor(.white.opacity(0.8))
                                            }
                                            Text(el.symbol).font(.system(size: 14, weight: .heavy)).foregroundColor(.white)
                                            Text(el.name).font(.system(size: 9)).foregroundColor(.white.opacity(0.85))
                                        }
                                        .padding(4)
                                        .frame(width: 48, height: 52)
                                        .background(el.familyColor.opacity(0.24))
                                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(el.familyColor.opacity(0.6), lineWidth: 1))
                                        .cornerRadius(9)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 16)
                } else if selectedTab == 4 {
                    LazyVGrid(columns: presetColumns, spacing: 10) {
                        ForEach(ChemistryCatalog.classicExperiments) { exp in
                            Button {
                                if exp.id == "flame_test_lab" {
                                    showFlameTest = true
                                } else {
                                    dismiss()
                                    engine.runClassicExperiment(exp)
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(exp.icon).font(.system(size: 18))
                                        Text(exp.title).font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                                    }
                                    Text(exp.tag).font(.system(size: 10, weight: .bold)).foregroundColor(.cyan)
                                    Text(exp.subtitle).font(.system(size: 10.5)).foregroundColor(.gray).lineLimit(2)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                                .background(Color.white.opacity(0.06))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 1))
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                } else if selectedTab == 3 {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(ChemistryCatalog.gases.filter {
                            searchText.isEmpty || $0.name.contains(searchText) || $0.formula.localizedCaseInsensitiveContains(searchText)
                        }) { gas in
                            Button {
                                engine.addGas(gas.id)
                            } label: {
                                VStack(spacing: 5) {
                                    Image(systemName: "aqi.medium")
                                        .font(.system(size: 24))
                                        .foregroundColor(gas.color)
                                        .frame(width: 44, height: 40)
                                    Text(gas.formula)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("\(gas.name) · \(gas.trait)")
                                        .font(.system(size: 10))
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 4)
                                .background(gas.color.opacity(0.10))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(gas.color.opacity(0.35), lineWidth: 1))
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    if selectedTab == 1 {
                        ForEach(ChemistryCatalog.sortedSolutions.filter {
                            searchText.isEmpty || $0.name.contains(searchText) || $0.formula.localizedCaseInsensitiveContains(searchText) || $0.sortKey.localizedCaseInsensitiveContains(searchText)
                        }) { sol in
                            Button {
                                engine.addSolution(sol.id)
                            } label: {
                                VStack(spacing: 5) {
                                    ReagentBottleIcon(solution: sol)
                                        .frame(width: 44, height: 44)
                                    Text(sol.formula)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("\(sol.shortName) · \(sol.appearanceTrait)")
                                        .font(.system(size: 10.5))
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 4)
                                .background(Color.white.opacity(0.06))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 1))
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        let list = (selectedTab == 0 ? ChemistryCatalog.sortedMetals : ChemistryCatalog.sortedCompoundSolids).filter {
                            searchText.isEmpty || $0.name.contains(searchText) || $0.symbol.localizedCaseInsensitiveContains(searchText) || $0.sortKey.localizedCaseInsensitiveContains(searchText)
                        }
                        ForEach(list) { metal in
                            Button {
                                engine.addMetal(metal.id)
                            } label: {
                                VStack(spacing: 5) {
                                    MetalPelletClusterIcon(metal: metal)
                                        .frame(width: 44, height: 44)
                                    Text(metal.symbol)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("\(metal.name) · \(metal.appearanceTrait)")
                                        .font(.system(size: 10.5))
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 4)
                                .background(Color.white.opacity(0.06))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.12), lineWidth: 1))
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                }
            }
        }
        .background(Color(red: 0.07, green: 0.09, blue: 0.13))
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showFlameTest) {
            FlameTestView()
        }
        .presentationBackgroundInteraction(.enabled(upThrough: .fraction(0.44)))
    }
}

// MARK: - Authentic Lab Reagent Bottle Icon
struct ReagentBottleIcon: View {
    let solution: SolutionSubstance

    var body: some View {
        ZStack {
            // Bottle glass body
            RoundedRectangle(cornerRadius: 8)
                .fill(solution.bottleStyle == .brownLightProof ? Color.brown.opacity(0.55) : Color.white.opacity(0.12))
                .frame(width: 24, height: 24)
                .offset(y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(solution.bottleStyle == .brownLightProof ? Color.orange.opacity(0.65) : Color.white.opacity(0.4), lineWidth: 1.2)
                        .offset(y: 6)
                )

            // Liquid fill inside bottle
            RoundedRectangle(cornerRadius: 6)
                .fill(solution.color.swiftUIColor.opacity(0.9))
                .frame(width: 20, height: 12)
                .offset(y: 11)

            // Bottle neck & stopper
            RoundedRectangle(cornerRadius: 2)
                .fill(solution.bottleStyle == .rubberStopperAlkali ? Color(white: 0.25) : Color.gray.opacity(0.75))
                .frame(width: 10, height: 6)
                .offset(y: -10)

            // Fuming vapor indicator for HCl & conc. HNO3
            if solution.hasFumes {
                Text("〰")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(solution.fumeColor)
                    .rotationEffect(.degrees(-90))
                    .offset(y: -17)
            }
        }
    }
}

// MARK: - Authentic 3D Metallic Pellet Cluster Icon
struct MetalPelletClusterIcon: View {
    let metal: MetalSubstance

    var body: some View {
        ZStack {
            pellet(size: 16).offset(x: -7, y: 5)
            pellet(size: 14).offset(x: 8, y: 6)
            pellet(size: 20).offset(x: 0, y: -2)
        }
    }

    private func pellet(size: CGFloat) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [metal.highlight, metal.baseColor, metal.shadowColor],
                    center: UnitPoint(x: 0.32, y: 0.30),
                    startRadius: 1,
                    endRadius: size * 0.6
                )
            )
            .frame(width: size, height: size)
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(metal.hasWaxySheen ? 0.5 : 0.25), lineWidth: 0.8)
            )
            .shadow(color: .black.opacity(0.45), radius: 3, y: 2)
    }
}
