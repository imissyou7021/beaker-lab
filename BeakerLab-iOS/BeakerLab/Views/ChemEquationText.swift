import SwiftUI

/// Renders PRC Chemistry Textbook standard equations with reaction conditions
/// stacked cleanly ABOVE (and optionally BELOW) a crisp double horizontal equals bar (════).
/// Example input: "2H₂ + O₂ =(点燃) 2H₂O" or "2KClO₃ =(MnO₂/△) 2KCl + 3O₂↑"
struct ChemEquationText: View {
    let raw: String
    var fontSize: CGFloat = 16
    var color: Color = .white

    private var parsed: (lhs: String, top: String?, bot: String?, rhs: String)? {
        // 1. Check for condition syntax `=(top)` or `=(top/bot)`
        if let startRange = raw.range(of: "=("),
           let endRange = raw[startRange.upperBound...].range(of: ")") {
            let lhs = raw[..<startRange.lowerBound].trimmingCharacters(in: .whitespaces)
            let cond = String(raw[startRange.upperBound..<endRange.lowerBound])
            let rhs = raw[endRange.upperBound...].trimmingCharacters(in: .whitespaces)
            let parts = cond.split(separator: "/").map(String.init)
            return (lhs, parts.first, parts.count > 1 ? parts[1] : nil, rhs)
        }
        // 2. Check for plain chemical equation ` = `
        if let eqRange = raw.range(of: " = ") {
            let lhs = String(raw[..<eqRange.lowerBound])
            let rhs = String(raw[eqRange.upperBound...])
            return (lhs, nil, nil, rhs)
        }
        return nil
    }

    var body: some View {
        if let p = parsed {
            HStack(alignment: .center, spacing: 5) {
                Text(p.lhs)
                    .font(.system(size: fontSize, weight: .bold))
                    .foregroundColor(color)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                VStack(spacing: 1.5) {
                    if let top = p.top, !top.isEmpty {
                        Text(top)
                            .font(.system(size: max(9, fontSize * 0.58), weight: .bold))
                            .foregroundColor(Color(red: 0.71, green: 0.33, blue: 0.04))
                            .fixedSize()
                    }
                    VStack(spacing: 2) {
                        Rectangle().fill(color).frame(height: 1.4)
                        Rectangle().fill(color).frame(height: 1.4)
                    }
                    .frame(minWidth: p.top != nil ? 28 : 20, maxWidth: p.top != nil ? 48 : 24)
                    if let bot = p.bot, !bot.isEmpty {
                        Text(bot)
                            .font(.system(size: max(8.5, fontSize * 0.54), weight: .bold))
                            .foregroundColor(.orange)
                            .fixedSize()
                    }
                }

                Text(p.rhs)
                    .font(.system(size: fontSize, weight: .bold))
                    .foregroundColor(color)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
            }
        } else {
            Text(raw)
                .font(.system(size: fontSize, weight: .bold))
                .foregroundColor(color)
                .multilineTextAlignment(.center)
        }
    }
}
