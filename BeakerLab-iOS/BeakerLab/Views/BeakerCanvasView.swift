import SwiftUI

/// High-performance 60fps SwiftUI Canvas rendering the entire screen as a pure-black glass beaker.
struct BeakerCanvasView: View {
    @ObservedObject var engine: FluidSimulationEngine
    @State private var lastFrameDate: Date? = nil
    @State private var lastDragPoint: CGPoint? = nil
    @State private var bottomSwipeStart: CGPoint? = nil

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { timeline in
                Canvas { ctx, size in
                    renderBeaker(ctx: &ctx, size: size)
                }
                .onChange(of: timeline.date) { _, newDate in
                    engine.viewportSize = geo.size
                    let dt = lastFrameDate.map { newDate.timeIntervalSince($0) } ?? (1.0 / 60.0)
                    lastFrameDate = newDate
                    engine.step(dt: dt)
                }
            }
            .background(Color.white)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let loc = value.location
                        if lastDragPoint == nil {
                            if engine.matchActive && hypot(loc.x - engine.matchPosition.x, loc.y - engine.matchPosition.y) < 58 {
                                engine.matchDragging = true
                            } else if loc.y > geo.size.height - 76 {
                                bottomSwipeStart = loc
                            }
                            lastDragPoint = loc
                            return
                        }

                        if engine.matchActive && engine.matchDragging {
                            let nx = max(20, min(geo.size.width - 20, loc.x))
                            let ny = max(80, min(geo.size.height - 20, loc.y))
                            engine.matchVelocity = CGVector(dx: nx - engine.matchPosition.x, dy: ny - engine.matchPosition.y)
                            engine.matchPosition = CGPoint(x: nx, y: ny)
                            return
                        }

                        if let start = bottomSwipeStart {
                            let dx = loc.x - start.x
                            if abs(dx) > 48 {
                                if start.x < geo.size.width * 0.45 && dx > 48 {
                                    engine.setHeater(true, side: .left)
                                } else if start.x > geo.size.width * 0.55 && dx < -48 {
                                    engine.setHeater(true, side: .right)
                                } else if engine.heaterOn {
                                    if (engine.heaterSide == .left && dx < -48) || (engine.heaterSide == .right && dx > 48) {
                                        engine.setHeater(false, side: engine.heaterSide)
                                    }
                                }
                                bottomSwipeStart = nil
                            }
                        }

                        if let prev = lastDragPoint {
                            engine.handleFluidDrag(from: prev, to: loc)
                        }
                        lastDragPoint = loc
                    }
                    .onEnded { value in
                        let travel = hypot(value.translation.width, value.translation.height)
                        if travel < 10 && !engine.matchDragging {
                            engine.handleTap(at: value.location)
                        }
                        engine.matchDragging = false
                        lastDragPoint = nil
                        bottomSwipeStart = nil
                    }
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - 60FPS Canvas Drawing
    private func renderBeaker(ctx: inout GraphicsContext, size: CGSize) {
        let W = size.width
        let H = size.height

        // 1. Heater bottom ambient glow
        if engine.heaterGlow > 0.02 {
            let rect = CGRect(x: 0, y: H - 180, width: W, height: 180)
            ctx.fill(
                Path(rect),
                with: .linearGradient(
                    Gradient(colors: [Color.orange.opacity(0.34 * engine.heaterGlow), .clear]),
                    startPoint: CGPoint(x: W / 2, y: H),
                    endPoint: CGPoint(x: W / 2, y: H - 180)
                )
            )
        }

        // 2. Dynamic fluid pouring stream
        if let ps = engine.pourStream, ps.headY > ps.tailY {
            var streamPath = Path()
            let segs = 16
            for i in 0...segs {
                let t = Double(i) / Double(segs)
                let y = ps.tailY + (ps.headY - ps.tailY) * CGFloat(t)
                let sway = CGFloat(sin(ps.phase + t * 5.2) * (2.6 * t))
                let hw = CGFloat((6.8 - 2.6 * t) + sin(ps.phase * 1.4 + t * 8) * 0.6)
                let pt = CGPoint(x: ps.x + sway - hw, y: y)
                if i == 0 { streamPath.move(to: pt) } else { streamPath.addLine(to: pt) }
            }
            for i in stride(from: segs, through: 0, by: -1) {
                let t = Double(i) / Double(segs)
                let y = ps.tailY + (ps.headY - ps.tailY) * CGFloat(t)
                let sway = CGFloat(sin(ps.phase + t * 5.2) * (2.6 * t))
                let hw = CGFloat((6.8 - 2.6 * t) + sin(ps.phase * 1.4 + t * 8) * 0.6)
                streamPath.addLine(to: CGPoint(x: ps.x + sway + hw, y: y))
            }
            streamPath.closeSubpath()
            let streamCol = RGBAColor(r: ps.color.r, g: ps.color.g, b: ps.color.b, a: min(0.86, ps.color.a + 0.34)).swiftUIColor
            ctx.fill(streamPath, with: .color(streamCol))
        }

        // 3. Airborne liquid splash droplets
        for sp in engine.splashes {
            let col = RGBAColor(r: sp.color.r, g: sp.color.g, b: sp.color.b, a: min(0.9, sp.color.a + 0.45)).swiftUIColor
            ctx.fill(Path(ellipseIn: CGRect(x: sp.x - sp.radius, y: sp.y - sp.radius, width: sp.radius * 2, height: sp.radius * 2)), with: .color(col))
        }

        // 4. Sealed NO2 headspace tint + Gas clouds above liquid
        if engine.air.no2Pct > 1.5 {
            let topLiq = engine.liquidVolume > 5 ? engine.liquidTopY : H
            ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: topLiq)), with: .color(Color.orange.opacity(min(0.40, (engine.air.no2Pct / 100.0) * 0.9))))
        }
        for g in engine.gases {
            let rect = CGRect(x: g.x - g.radius, y: g.y - g.radius, width: g.radius * 2, height: g.radius * 2)
            ctx.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [g.color.opacity(max(0, g.alpha)), .clear]),
                    center: CGPoint(x: g.x, y: g.y),
                    startRadius: 1,
                    endRadius: g.radius
                )
            )
        }

        // 5. Full-width liquid body + underwater plumes (lifted cleanly above heating coil!)
        let beakerBotY = engine.beakerBottomY
        if engine.liquidVolume > 1 {
            let stepX = W / CGFloat(engine.waveCount - 1)
            var liquidPath = Path()
            var meniscusPath = Path()

            let firstPt = CGPoint(x: 0, y: engine.liquidSurfaceY(at: 0) + CGFloat(engine.waveY[0]))
            liquidPath.move(to: firstPt)
            meniscusPath.move(to: firstPt)
            for i in 1..<engine.waveCount {
                let px = CGFloat(i) * stepX
                let py = engine.liquidSurfaceY(at: px) + CGFloat(engine.waveY[i])
                liquidPath.addLine(to: CGPoint(x: px, y: py))
                meniscusPath.addLine(to: CGPoint(x: px, y: py))
            }
            liquidPath.addLine(to: CGPoint(x: W, y: beakerBotY))
            liquidPath.addLine(to: CGPoint(x: 0, y: beakerBotY))
            liquidPath.closeSubpath()

            let c = engine.liquidColor
            let topCol = RGBAColor(r: c.r, g: c.g, b: c.b, a: min(0.85, c.a * 1.05)).swiftUIColor
            let botCol = RGBAColor(r: c.r * 0.72, g: c.g * 0.76, b: c.b * 0.85, a: min(0.92, c.a * 1.38)).swiftUIColor
            ctx.fill(
                liquidPath,
                with: .linearGradient(
                    Gradient(colors: [topCol, botCol]),
                    startPoint: CGPoint(x: 0, y: engine.liquidTopY),
                    endPoint: CGPoint(x: 0, y: beakerBotY)
                )
            )

            // Underwater diffusion plumes
            ctx.drawLayer { layer in
                layer.clip(to: liquidPath)
                for pl in engine.plumes {
                    let pCol = RGBAColor(r: pl.color.r, g: pl.color.g, b: pl.color.b, a: pl.alpha).swiftUIColor
                    let rect = CGRect(x: pl.x - pl.radius, y: pl.y - pl.radius, width: pl.radius * 2, height: pl.radius * 2)
                    layer.fill(
                        Path(ellipseIn: rect),
                        with: .radialGradient(Gradient(colors: [pCol, .clear]), center: CGPoint(x: pl.x, y: pl.y), startRadius: 1, endRadius: pl.radius)
                    )
                }
            }

            ctx.stroke(meniscusPath, with: .color(.white.opacity(0.58)), lineWidth: 2.2)
        }

        // Crisp glass bottom line separating beaker from the heating coil bay underneath
        if engine.heaterSlide > 0.02 {
            ctx.fill(Path(CGRect(x: 0, y: beakerBotY, width: W, height: H - beakerBotY)), with: .color(.black.opacity(0.82)))
            var glassLine = Path()
            glassLine.move(to: CGPoint(x: 0, y: beakerBotY))
            glassLine.addLine(to: CGPoint(x: W, y: beakerBotY))
            ctx.stroke(glassLine, with: .color(.white.opacity(0.32 * engine.heaterSlide)), lineWidth: 2.2)
        }

        // 6. Precipitates
        for pr in engine.precipitates {
            let rect = CGRect(x: pr.x - pr.radius, y: pr.y - pr.radius, width: pr.radius * 2, height: pr.radius * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(pr.color.opacity(0.9)))
        }

        // 7. Authentic metallic spheres (NO text painted on pellets!)
        for p in engine.pellets {
            guard let m = ChemistryCatalog.metals[p.metalId] else { continue }
            let rect = CGRect(x: p.x - p.radius, y: p.y - p.radius, width: p.radius * 2, height: p.radius * 2)
            let sphere = Path(ellipseIn: rect)
            ctx.fill(
                sphere,
                with: .radialGradient(
                    Gradient(colors: [m.highlight, m.baseColor, m.shadowColor]),
                    center: CGPoint(x: p.x - p.radius * 0.35, y: p.y - p.radius * 0.35),
                    startRadius: p.radius * 0.08,
                    endRadius: p.radius
                )
            )
            if p.coating > 0.02, let coat = p.coatingColor {
                ctx.fill(sphere, with: .color(coat.opacity(p.coating * 0.84)))
            }
            let glintRect = CGRect(x: p.x - p.radius * 0.54, y: p.y - p.radius * 0.54, width: p.radius * 0.44, height: p.radius * 0.44)
            ctx.fill(Path(ellipseIn: glintRect), with: .color(.white.opacity(0.42)))
            ctx.stroke(sphere, with: .color(.white.opacity(0.22)), lineWidth: 0.8)
        }

        // 8. Rising Bubbles
        for bu in engine.bubbles {
            let rect = CGRect(x: bu.x - bu.radius, y: bu.y - bu.radius, width: bu.radius * 2, height: bu.radius * 2)
            let path = Path(ellipseIn: rect)
            ctx.fill(path, with: .color(.white.opacity(0.35)))
            ctx.stroke(path, with: .color(.white.opacity(0.85)), lineWidth: 1.0)
        }

        // 9. Ballistic Streaking Sparks, Plasma Fireballs, Shockwaves & Screen Flash
        for sp in engine.sparks {
            var trail = Path()
            trail.move(to: CGPoint(x: sp.px, y: sp.py))
            trail.addLine(to: CGPoint(x: sp.x, y: sp.y))
            ctx.stroke(trail, with: .color(sp.color.opacity(min(1, sp.life * 2.8))), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
        for fb in engine.fireballs {
            let t = fb.age / fb.maxAge
            let rect = CGRect(x: fb.x - fb.radius, y: fb.y - fb.radius, width: fb.radius * 2, height: fb.radius * 2)
            let colors: [Color]
            if t < 0.28 {
                colors = [.white.opacity(0.95 * (1 - t)), .cyan.opacity(0.85 * (1 - t * 0.5)), .orange.opacity(0.45 * (1 - t)), .clear]
            } else if t < 0.62 {
                let p = (t - 0.28) / 0.34
                colors = [.yellow.opacity((1 - p) * 0.72), .orange.opacity((1 - p * 0.6) * 0.65), .gray.opacity(0.28 * p), .clear]
            } else {
                let p = (t - 0.62) / 0.38
                colors = [.gray.opacity((1 - p) * 0.36), .clear]
            }
            ctx.fill(Path(ellipseIn: rect), with: .radialGradient(Gradient(colors: colors), center: CGPoint(x: fb.x, y: fb.y), startRadius: fb.radius * 0.08, endRadius: fb.radius))
        }
        if let fl = engine.flashBurst {
            let rect = CGRect(x: fl.x - fl.radius, y: fl.y - fl.radius, width: fl.radius * 2, height: fl.radius * 2)
            ctx.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(Gradient(colors: [fl.color.opacity(fl.alpha), .clear]), center: CGPoint(x: fl.x, y: fl.y), startRadius: 2, endRadius: fl.radius)
            )
        }
        for sw in engine.shockwaves {
            let rect = CGRect(x: sw.x - sw.radius, y: sw.y - sw.radius, width: sw.radius * 2, height: sw.radius * 2)
            ctx.stroke(Path(ellipseIn: rect), with: .color(sw.color.opacity(max(0, sw.alpha))), lineWidth: sw.lineWidth)
        }
        if engine.screenFlashAlpha > 0.01 {
            ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(Color(red: 0.88, green: 0.95, blue: 1.0).opacity(engine.screenFlashAlpha * 0.68)))
        }

        // 10. Bottom Slide-Out Serpentine Heating Coil (Left or Right)
        if engine.heaterSlide > 0.01 {
            let coilW = W * 0.78
            let offset = CGFloat(1.0 - engine.heaterSlide) * (coilW + 40)
            let startX = engine.heaterSide == .left ? (W * 0.11 - offset) : (W * 0.11 + offset)
            let baseY = H - 8
            var coilPath = Path()
            let steps = 88
            for i in 0...steps {
                let t = Double(i) / Double(steps)
                let cx = startX + CGFloat(t) * coilW
                let cy = baseY - 5 - CGFloat(abs(sin(t * 11 * .pi))) * 9
                if i == 0 { coilPath.move(to: CGPoint(x: cx, y: cy)) } else { coilPath.addLine(to: CGPoint(x: cx, y: cy)) }
            }
            ctx.stroke(coilPath, with: .color(Color.orange.opacity(0.9 * engine.heaterGlow + 0.25)), style: StrokeStyle(lineWidth: 5.0, lineCap: .round, lineJoin: .round))
            ctx.stroke(coilPath, with: .color(Color.yellow.opacity(0.75 * engine.heaterGlow)), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        }

        // 11. Photorealistic Wooden Matchstick + Living Multi-Layer Flame
        if engine.matchActive {
            let mx = engine.matchPosition.x
            let my = engine.matchPosition.y
            let t = engine.matchFlicker
            let flare = engine.matchStrikeAge < 0.35 ? (1.0 + (0.35 - engine.matchStrikeAge) * 1.4) : 1.0
            let sway1 = CGFloat(sin(t) * 2.6 + sin(t * 2.3) * 1.1 + engine.matchFlameBend)
            let sway2 = CGFloat(cos(t * 1.4) * 2.4)

            // Warm ambient light aura
            let auraR = CGFloat(72 * flare)
            ctx.fill(
                Path(ellipseIn: CGRect(x: mx - auraR, y: my - 14 - auraR, width: auraR * 2, height: auraR * 2)),
                with: .radialGradient(Gradient(colors: [Color.orange.opacity(0.44), Color.orange.opacity(0.14), .clear]), center: CGPoint(x: mx, y: my - 14), startRadius: 3, endRadius: auraR)
            )

            // Tapered wooden stick + charred neck + 3D red-brown sulfur match head
            ctx.drawLayer { layer in
                layer.translateBy(x: mx, y: my)
                layer.rotate(by: .radians(0.76))
                var wood = Path()
                wood.move(to: CGPoint(x: 4, y: -2.2))
                wood.addLine(to: CGPoint(x: 84, y: -3.1))
                wood.addLine(to: CGPoint(x: 84, y: 3.1))
                wood.addLine(to: CGPoint(x: 4, y: 2.2))
                wood.closeSubpath()
                layer.fill(wood, with: .linearGradient(Gradient(colors: [Color(red: 0.95, green: 0.82, blue: 0.64), Color(red: 0.81, green: 0.63, blue: 0.40), Color(red: 0.55, green: 0.36, blue: 0.18)]), startPoint: CGPoint(x: 0, y: -3), endPoint: CGPoint(x: 0, y: 3)))

                layer.fill(Path(CGRect(x: 2, y: -2.4, width: 14, height: 4.8)), with: .linearGradient(Gradient(colors: [Color(red: 0.11, green: 0.07, blue: 0.05), .clear]), startPoint: CGPoint(x: 2, y: 0), endPoint: CGPoint(x: 16, y: 0)))

                let headRect = CGRect(x: -6, y: -4.4, width: 12, height: 8.8)
                layer.fill(Path(ellipseIn: headRect), with: .radialGradient(Gradient(colors: [Color(red: 0.86, green: 0.15, blue: 0.15), Color(red: 0.50, green: 0.11, blue: 0.11), Color(red: 0.12, green: 0.05, blue: 0.04)]), center: CGPoint(x: -1, y: -1.5), startRadius: 0.8, endRadius: 6.2))
                layer.fill(Path(ellipseIn: CGRect(x: -4.5, y: -2.9, width: 4.2, height: 4.2)), with: .color(.orange.opacity(0.75)))
            }

            // Multi-layer living flame (Outer Orange -> Mid Gold -> White Core -> Blue Base)
            let fh = (36 + sway2) * CGFloat(flare)
            let fw = CGFloat(12.5 * flare)
            var outer = Path()
            outer.move(to: CGPoint(x: mx, y: my + 4))
            outer.addCurve(to: CGPoint(x: mx + sway1, y: my - fh), control1: CGPoint(x: mx - fw, y: my - 4), control2: CGPoint(x: mx - fw * 0.72 + sway1 * 0.45, y: my - fh * 0.62))
            outer.addCurve(to: CGPoint(x: mx, y: my + 4), control1: CGPoint(x: mx + fw * 0.72 + sway1 * 0.45, y: my - fh * 0.62), control2: CGPoint(x: mx + fw, y: my - 4))
            ctx.fill(outer, with: .linearGradient(Gradient(colors: [Color.orange.opacity(0.94), Color.orange.opacity(0.2)]), startPoint: CGPoint(x: mx, y: my + 2), endPoint: CGPoint(x: mx + sway1, y: my - fh)))

            let midH = fh * 0.74, midW = fw * 0.66
            var mid = Path()
            mid.move(to: CGPoint(x: mx, y: my + 2))
            mid.addCurve(to: CGPoint(x: mx + sway1 * 0.72, y: my - midH), control1: CGPoint(x: mx - midW, y: my - 3), control2: CGPoint(x: mx - midW * 0.65 + sway1 * 0.38, y: my - midH * 0.6))
            mid.addCurve(to: CGPoint(x: mx, y: my + 2), control1: CGPoint(x: mx + midW * 0.65 + sway1 * 0.38, y: my - midH * 0.6), control2: CGPoint(x: mx + midW, y: my - 3))
            ctx.fill(mid, with: .color(.yellow.opacity(0.95)))

            let coreH = fh * 0.44, coreW = fw * 0.34
            var core = Path()
            core.move(to: CGPoint(x: mx, y: my + 1))
            core.addCurve(to: CGPoint(x: mx + sway1 * 0.35, y: my - coreH), control1: CGPoint(x: mx - coreW, y: my - 2), control2: CGPoint(x: mx - coreW * 0.5 + sway1 * 0.2, y: my - coreH * 0.6))
            core.addCurve(to: CGPoint(x: mx, y: my + 1), control1: CGPoint(x: mx + coreW * 0.5 + sway1 * 0.2, y: my - coreH * 0.6), control2: CGPoint(x: mx + coreW, y: my - 2))
            ctx.fill(core, with: .color(Color(red: 1.0, green: 0.99, blue: 0.91)))

            ctx.fill(Path(ellipseIn: CGRect(x: mx - 5.2, y: my - 5.1, width: 10.4, height: 7.2)), with: .color(.cyan.opacity(0.75)))
        }

        // 12. Left-Edge Beaker Graduation Marks (100 - 500 mL)
        let maxH = engine.maxFillHeight
        for ml in stride(from: 100, through: 500, by: 100) {
            let ty = beakerBotY - CGFloat(Double(ml) / 500.0) * maxH
            var tick = Path()
            tick.move(to: CGPoint(x: 0, y: ty))
            tick.addLine(to: CGPoint(x: 18, y: ty))
            ctx.stroke(tick, with: .color(.white.opacity(0.24)), lineWidth: 1.2)
            ctx.draw(Text("\(ml) mL").font(.system(size: 10.5, weight: .semibold)).foregroundColor(.white.opacity(0.35)), at: CGPoint(x: 42, y: ty))
        }
    }
}
