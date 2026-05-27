import SwiftUI

enum AkademiaAchievementBadgeStyle {
    case shieldLevel(Int)
    case gem(multiplier: Int?)
    case burst(String)
    case medal(text: String, subtitle: String?)
    case rank(Int, label: String)
}

struct AkademiaAchievementBadgeView: View {
    let style: AkademiaAchievementBadgeStyle
    var size: CGFloat = 120

    var body: some View {
        Color.clear
            .frame(width: size, height: size)
            .overlay(alignment: .top) {
                Image(style.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: style.renderedAssetSize(for: size).width, height: style.renderedAssetSize(for: size).height)
                    .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
    }
}

private extension AkademiaAchievementBadgeStyle {
    var assetName: String {
        switch self {
        case .shieldLevel:
            return "AchievementLevel"
        case .gem:
            return multiplierAssetName
        case .burst:
            return "AchievementCombo"
        case .medal(_, let subtitle):
            return subtitle == nil ? "AchievementRibbonLevel" : "AchievementBest"
        case .rank(let rank, _):
            return rank == 2 ? "AchievementRankSecond" : "AchievementRankTop"
        }
    }

    func renderedAssetSize(for frameSize: CGFloat) -> CGSize {
        let scale = frameSize / designFrameSide
        return CGSize(width: exportedSize.width * scale, height: exportedSize.height * scale)
    }

    private var designFrameSide: CGFloat {
        switch self {
        case .rank(let rank, _):
            return rank == 2 ? 120 : 200
        case .shieldLevel:
            return 200
        case .gem, .burst, .medal:
            return 120
        }
    }

    private var exportedSize: CGSize {
        switch self {
        case .shieldLevel:
            return CGSize(width: 200, height: 258)
        case .rank(let rank, _):
            return rank == 2 ? CGSize(width: 120, height: 142) : CGSize(width: 203, height: 269)
        case .gem(let multiplier):
            return multiplier == 4 ? CGSize(width: 120, height: 140) : CGSize(width: 120, height: 154)
        case .burst:
            return CGSize(width: 120, height: 155)
        case .medal(_, let subtitle):
            return subtitle == nil ? CGSize(width: 131, height: 151) : CGSize(width: 120, height: 155)
        }
    }

    private var multiplierAssetName: String {
        switch self {
        case .gem(let multiplier) where multiplier == 4:
            return "AchievementLightning"
        default:
            return "AchievementFastStart"
        }
    }
}

private struct AkademiaGeneratedAchievementBadgeView: View {
    let style: AkademiaAchievementBadgeStyle
    var size: CGFloat = 120

    var body: some View {
        ZStack {
            badgeBody
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.18), radius: size * 0.16, y: size * 0.11)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var badgeBody: some View {
        switch style {
        case .shieldLevel(let level):
            shield(level: level)
        case .gem(let multiplier):
            gem(multiplier: multiplier)
        case .burst(let text):
            burst(text: text)
        case .medal(let text, let subtitle):
            medal(text: text, subtitle: subtitle)
        case .rank(let rank, let label):
            rankBadge(rank: rank, label: label)
        }
    }

    private func shield(level: Int) -> some View {
        ZStack {
            ShieldShape()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.9, blue: 0.38), Color(red: 0.95, green: 0.63, blue: 0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(ShieldShape().stroke(Color(red: 0.77, green: 0.56, blue: 0.04), lineWidth: size * 0.04))
                .frame(width: size * 0.72, height: size * 0.76)
                .offset(y: -size * 0.04)

            Text("\(level)")
                .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.63, green: 0.44, blue: 0.12))
                .offset(y: -size * 0.08)

            ribbon(text: "УРОВЕНЬ")
                .offset(y: size * 0.24)
        }
    }

    private func gem(multiplier: Int?) -> some View {
        ZStack(alignment: .topTrailing) {
            HexagonShape()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.9, green: 0.55, blue: 1), Color(red: 0.42, green: 0.16, blue: 0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(HexagonShape().stroke(Color(red: 0.62, green: 0.28, blue: 1), lineWidth: size * 0.035))
                .frame(width: size * 0.7, height: size * 0.7)

            Image(systemName: "paperplane.fill")
                .font(.system(size: size * 0.21, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: size * 0.36, height: size * 0.36)
                .background(.white.opacity(0.24), in: Circle())
                .offset(x: -size * 0.17, y: size * 0.2)

            if let multiplier {
                Text("x\(multiplier)")
                    .font(.system(size: size * 0.13, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.58, green: 0.39, blue: 0))
                    .padding(.horizontal, size * 0.08)
                    .frame(height: size * 0.2)
                    .background(Color(red: 1, green: 0.78, blue: 0.08), in: Capsule())
                    .offset(x: -size * 0.02, y: size * 0.12)
            }
        }
    }

    private func burst(text: String) -> some View {
        ZStack {
            StarburstShape(points: 14)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.67, blue: 0.27), Color(red: 0.95, green: 0.33, blue: 0.14)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(StarburstShape(points: 14).stroke(Color(red: 0.9, green: 0.38, blue: 0.14), lineWidth: size * 0.025))
                .frame(width: size * 0.78, height: size * 0.78)

            VStack(spacing: 0) {
                Text(text)
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                Text("дней")
                    .font(.system(size: size * 0.1, weight: .bold))
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.16), radius: 1, y: 1)
        }
    }

    private func medal(text: String, subtitle: String?) -> some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color(red: 0.72, green: 0.75, blue: 0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(Circle().stroke(Color(red: 0.69, green: 0.72, blue: 0.78), lineWidth: size * 0.035))
                .frame(width: size * 0.62, height: size * 0.62)

            ribbon(text: "УРОВЕНЬ \(text)")
                .rotationEffect(.degrees(-10))
                .offset(y: size * 0.2)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: size * 0.11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(red: 0.52, green: 0.55, blue: 0.6))
                    .offset(y: -size * 0.02)
            }
        }
    }

    private func rankBadge(rank: Int, label: String) -> some View {
        ZStack {
            RibbonTailShape()
                .fill(
                    LinearGradient(
                        colors: [AkademiaColor.accentPink, Color(red: 0.55, green: 0, blue: 0.18)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.46, height: size * 0.44)
                .offset(y: size * 0.2)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.92, blue: 0.38), Color(red: 0.93, green: 0.71, blue: 0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(Circle().stroke(Color(red: 0.82, green: 0.63, blue: 0.08), lineWidth: size * 0.035))
                .frame(width: size * 0.69, height: size * 0.69)

            VStack(spacing: 0) {
                Text("\(rank)")
                    .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                Text(label)
                    .font(.system(size: size * 0.1, weight: .bold, design: .rounded))
                    .textCase(.uppercase)
            }
            .foregroundStyle(Color(red: 0.47, green: 0.31, blue: 0.1))
            .offset(y: -size * 0.02)
        }
    }

    private func ribbon(text: String) -> some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [AkademiaColor.accentPink, Color(red: 0.72, green: 0, blue: 0.24)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size * 0.72, height: size * 0.22)

            Text(text)
                .font(.system(size: size * 0.105, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

struct AkademiaLevelProgressView: View {
    let progress: Double
    var leadingTitle = "Аналитик"
    var trailingTitle = "Эксперт"

    private let tickCount = 5

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(UIColor.tertiarySystemFill))
                        .frame(height: 6)

                    Capsule()
                        .fill(AkademiaColor.accentPink)
                        .frame(width: max(6, proxy.size.width * min(max(progress, 0), 1)), height: 6)

                    HStack {
                        ForEach(0..<tickCount, id: \.self) { index in
                            Circle()
                                .fill(Color(UIColor.systemGray4))
                                .frame(width: 4, height: 4)
                            if index < tickCount - 1 {
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .offset(y: 9)
                }
                .frame(height: 24)
            }
            .frame(height: 24)
            .padding(.horizontal, 16)
            .accessibilityLabel("Уровень")
            .accessibilityValue("\(Int((progress * 100).rounded())) процентов")

            HStack {
                Text(leadingTitle)
                Spacer()
                Text(trailingTitle)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
    }
}

private struct ShieldShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.22), control1: CGPoint(x: rect.midX + rect.width * 0.2, y: rect.minY + rect.height * 0.06), control2: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.minY + rect.height * 0.1))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.58), control2: CGPoint(x: rect.midX + rect.width * 0.24, y: rect.maxY - rect.height * 0.08))
        path.addCurve(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.22), control1: CGPoint(x: rect.midX - rect.width * 0.24, y: rect.maxY - rect.height * 0.08), control2: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.58))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY), control1: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.minY + rect.height * 0.1), control2: CGPoint(x: rect.midX - rect.width * 0.2, y: rect.minY + rect.height * 0.06))
        path.closeSubpath()
        return path
    }
}

private struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let points = stride(from: -CGFloat.pi / 2, to: CGFloat.pi * 1.5, by: CGFloat.pi / 3).map {
            CGPoint(x: rect.midX + cos($0) * rect.width / 2, y: rect.midY + sin($0) * rect.height / 2)
        }
        var path = Path()
        path.move(to: points[0])
        points.dropFirst().forEach { path.addLine(to: $0) }
        path.closeSubpath()
        return path
    }
}

private struct StarburstShape: Shape {
    let points: Int

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.86
        var path = Path()

        for index in 0..<(points * 2) {
            let angle = -CGFloat.pi / 2 + CGFloat(index) * CGFloat.pi / CGFloat(points)
            let radius = index.isMultiple(of: 2) ? outer : inner
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }

        path.closeSubpath()
        return path
    }
}

private struct RibbonTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY * 0.82))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
