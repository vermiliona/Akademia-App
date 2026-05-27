import SwiftUI

enum AkademiaColor {
    static let backgroundSecondary = Color(red: 0.949, green: 0.949, blue: 0.969)
    static let labelPrimary = Color(red: 0.102, green: 0.102, blue: 0.102)
    static let labelSecondary = Color(red: 0.447, green: 0.447, blue: 0.447)
    static let controlFillTertiary = Color(red: 0.929, green: 0.929, blue: 0.929)
    static let controlChrome = Color(red: 0.969, green: 0.969, blue: 0.969)
    static let accentBlue = Color(red: 0.0, green: 0.478, blue: 1.0)
    static let accentPink = Color(red: 1.0, green: 0.176, blue: 0.333)
    static let selectedDateFill = Color(red: 1.0, green: 0.875, blue: 0.906)
    static let accentBlobPink = Color(red: 0.745, green: 0, blue: 0.243)
}

enum AkademiaTypography {
    static let largeTitleEmphasized = Font.system(size: 34, weight: .bold)
    static let title1Emphasized = Font.system(size: 28, weight: .bold)
    static let subheadlineEmphasized = Font.system(size: 15, weight: .semibold)
    static let tabLabel = Font.system(size: 10, weight: .semibold)
}

struct AkademiaAvatarButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            AkademiaAvatarImage(size: 40, strokeWidth: 1.5)
        }
        .buttonStyle(.plain)
        .frame(width: 44, height: 44)
        .glassEffect(.regular.interactive(), in: .circle)
        .accessibilityLabel("Открыть профиль")
    }
}

struct AkademiaToolbarAvatarButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            AkademiaAvatarImage(size: 40, strokeWidth: 1.5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Открыть профиль")
    }
}

struct AkademiaCloseButton: View {
    var accessibilityLabel = "Закрыть"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
        }
        .accessibilityLabel(accessibilityLabel)
    }
}

private struct AkademiaAvatarImage: View {
    let size: CGFloat
    let strokeWidth: CGFloat

    var body: some View {
        Image("SummaryAvatar")
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: strokeWidth))
    }
}

enum AkademiaTopToolbarMetrics {
    static let contentHeight: CGFloat = 62
    static let softEdgeHeight: CGFloat = 28
}

struct AkademiaTopToolbar: View {
    let title: String
    let onProfileTap: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(title)
                .font(AkademiaTypography.largeTitleEmphasized)
                .tracking(0.4)
                .frame(height: 44, alignment: .center)
                .foregroundStyle(AkademiaColor.labelPrimary)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 12)

            AkademiaAvatarButton(action: onProfileTap)
        }
        .frame(height: 44)
    }
}

struct AkademiaToolbarBackground: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(.regularMaterial)
                .overlay(AkademiaColor.backgroundSecondary.opacity(0.45))

            Rectangle()
                .fill(.regularMaterial)
                .overlay(
                    LinearGradient(
                        colors: [
                            AkademiaColor.backgroundSecondary.opacity(0.45),
                            AkademiaColor.backgroundSecondary.opacity(0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .mask(
                    LinearGradient(
                        colors: [.black, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: AkademiaTopToolbarMetrics.softEdgeHeight)
        }
    }
}

struct AkademiaAccentBackground: View {
    var accentY: CGFloat = -119
    var gradientStartY: CGFloat = 118

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                AkademiaColor.backgroundSecondary

                RoundedRectangle(cornerRadius: 1000)
                    .fill(AkademiaColor.accentBlobPink.opacity(0.25))
                    .frame(width: 600, height: 320)
                    .blur(radius: 100)
                    .opacity(0.7)
                    .position(x: proxy.size.width / 2, y: accentY + 160)

                LinearGradient(
                    colors: [
                        Color.white.opacity(0),
                        AkademiaColor.backgroundSecondary.opacity(0.82),
                        AkademiaColor.backgroundSecondary
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 360)
                .padding(.top, gradientStartY)
            }
            .ignoresSafeArea()
        }
        .allowsHitTesting(false)
    }
}
