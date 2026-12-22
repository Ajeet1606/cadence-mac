import AppKit
import SwiftUI

/// Loads the unified Cadence logo mark from the app bundle (`logo-mark.png`).
enum CadenceLogoAsset {
    static let markImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "logo-mark", withExtension: "png"),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        img.isTemplate = true
        return img
    }()
}

/// The unified Cadence recurring-arrows mark used across the app (sidebar, popover, menu bar).
struct CadenceMark: View {
    var color: Color = CadenceTheme.onPrimary
    var size: CGFloat = 16
    var showAlert: Bool = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let nsImg = CadenceLogoAsset.markImage {
                Image(nsImage: nsImg)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(color)
                    .frame(width: size, height: size)
            } else {
                Image(systemName: "arrow.2.circlepath")
                    .font(.system(size: size * 0.9, weight: .semibold))
                    .foregroundStyle(color)
            }

            if showAlert {
                Circle()
                    .fill(CadenceTheme.error)
                    .frame(width: max(size * 0.34, 5), height: max(size * 0.34, 5))
                    .offset(x: 2, y: -2)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Vector service logos matching the Stitch screens cleanly in both Light & Dark modes.
struct ServiceLogoView: View {
    let iconKey: ServiceIconKey
    var category: SubscriptionCategory = .other
    var containerSize: CGFloat = 30
    var useCardSurface: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: containerSize >= 44 ? 10 : 6, style: .continuous)
                .fill(useCardSurface ? CadenceTheme.cardBackground : CadenceTheme.subtleContainer)
                .overlay(
                    RoundedRectangle(cornerRadius: containerSize >= 44 ? 10 : 6, style: .continuous)
                        .strokeBorder(useCardSurface ? CadenceTheme.outlineVariant : Color.clear, lineWidth: 1)
                )

            glyph
                .frame(width: containerSize * 0.56, height: containerSize * 0.56)
        }
        .frame(width: containerSize, height: containerSize)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var glyph: some View {
        switch iconKey {
        case .figma:
            FigmaVectorMark()
        case .spotify:
            SpotifyVectorMark()
        case .netflix:
            NetflixVectorMark()
        case .github:
            Image(systemName: "chevron.left.forwardslash.chevron.right")
                .font(.system(size: containerSize * 0.42, weight: .bold))
                .foregroundStyle(CadenceTheme.onSurface)
        case .youtube:
            YouTubeVectorMark()
        case .domain:
            Image(systemName: "globe")
                .font(.system(size: containerSize * 0.48, weight: .medium))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
        case .icloud:
            Image(systemName: "cloud.fill")
                .font(.system(size: containerSize * 0.48, weight: .medium))
                .foregroundStyle(CadenceTheme.primary)
        case .prime:
            Image(systemName: "bag.fill")
                .font(.system(size: containerSize * 0.45, weight: .medium))
                .foregroundStyle(CadenceTheme.onSurfaceVariant)
        case .adobe:
            Image(systemName: "a.square.fill")
                .font(.system(size: containerSize * 0.52, weight: .semibold))
                .foregroundStyle(Color(red: 0.90, green: 0.14, blue: 0.10))
        case .xTwitter:
            XTwitterMark()
        case .instagram:
            InstagramVectorMark()
        case .linkedin:
            BadgeLetterMark(bg: Color(red: 0.039, green: 0.400, blue: 0.761), text: "in", isCircle: false, size: containerSize * 0.56)
        case .reddit:
            RedditVectorMark()
        case .discord:
            DiscordVectorMark()
        case .telegram:
            TelegramVectorMark()
        case .whatsapp:
            WhatsAppVectorMark()
        case .snapchat:
            SnapchatVectorMark()
        case .tiktok:
            TikTokVectorMark()
        case .facebook:
            BadgeLetterMark(bg: Color(red: 0.094, green: 0.467, blue: 0.949), text: "f", isCircle: true, size: containerSize * 0.56)
        case .threads:
            ThreadsVectorMark()
        case .twitch:
            TwitchVectorMark()
        case .pinterest:
            BadgeLetterMark(bg: Color(red: 0.902, green: 0.0, blue: 0.137), text: "P", isCircle: true, size: containerSize * 0.56)
        case .generic:
            Image(systemName: category.symbolName)
                .font(.system(size: containerSize * 0.46, weight: .medium))
                .foregroundStyle(CadenceTheme.primary)
        }
    }
}

private struct FigmaVectorMark: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let r = min(w, h) * 0.165
            let cx = w / 2.0
            let top = (h - 6 * r) / 2.0

            // Top-left (orange-red)
            ctx.fill(leftPill(x: cx - 2 * r, y: top, w: 2 * r, h: 2 * r, r: r), with: .color(Color(red: 0.949, green: 0.306, blue: 0.118)))
            // Top-right (coral)
            ctx.fill(rightPill(x: cx, y: top, w: 2 * r, h: 2 * r, r: r), with: .color(Color(red: 1.0, green: 0.447, blue: 0.384)))
            // Mid-left (purple)
            ctx.fill(leftPill(x: cx - 2 * r, y: top + 2 * r, w: 2 * r, h: 2 * r, r: r), with: .color(Color(red: 0.635, green: 0.349, blue: 1.0)))
            // Mid-right (blue circle)
            ctx.fill(Path(ellipseIn: CGRect(x: cx, y: top + 2 * r, width: 2 * r, height: 2 * r)), with: .color(Color(red: 0.102, green: 0.737, blue: 0.996)))
            // Bottom-left (green drop)
            var drop = Path(ellipseIn: CGRect(x: cx - 2 * r, y: top + 4 * r, width: 2 * r, height: 2 * r))
            drop.addRect(CGRect(x: cx - r, y: top + 4 * r, width: r, height: r))
            ctx.fill(drop, with: .color(Color(red: 0.039, green: 0.812, blue: 0.514)))
        }
    }

    private func leftPill(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, r: CGFloat) -> Path {
        var p = Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r)
        p.addRect(CGRect(x: x + w / 2, y: y, width: w / 2, height: h))
        return p
    }

    private func rightPill(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, r: CGFloat) -> Path {
        var p = Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r)
        p.addRect(CGRect(x: x, y: y, width: w / 2, height: h))
        return p
    }
}

private struct SpotifyVectorMark: View {
    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height)
            let rect = CGRect(x: (size.width - s) / 2, y: (size.height - s) / 2, width: s, height: s)
            ctx.fill(Path(ellipseIn: rect), with: .color(Color(red: 0.114, green: 0.725, blue: 0.329)))

            let scale = s / 24.0
            let ox = rect.minX
            let oy = rect.minY
            let stroke = StrokeStyle(lineWidth: 1.8 * scale, lineCap: .round)

            var p1 = Path()
            p1.move(to: CGPoint(x: ox + 7.2 * scale, y: oy + 9.6 * scale))
            p1.addQuadCurve(to: CGPoint(x: ox + 17.0 * scale, y: oy + 10.6 * scale), control: CGPoint(x: ox + 12.2 * scale, y: oy + 8.3 * scale))
            ctx.stroke(p1, with: .color(.white), style: stroke)

            var p2 = Path()
            p2.move(to: CGPoint(x: ox + 8.0 * scale, y: oy + 12.8 * scale))
            p2.addQuadCurve(to: CGPoint(x: ox + 15.8 * scale, y: oy + 13.5 * scale), control: CGPoint(x: ox + 12.0 * scale, y: oy + 11.7 * scale))
            ctx.stroke(p2, with: .color(.white), style: stroke)

            var p3 = Path()
            p3.move(to: CGPoint(x: ox + 8.8 * scale, y: oy + 15.8 * scale))
            p3.addQuadCurve(to: CGPoint(x: ox + 14.5 * scale, y: oy + 16.4 * scale), control: CGPoint(x: ox + 11.8 * scale, y: oy + 15.0 * scale))
            ctx.stroke(p3, with: .color(.white), style: stroke)
        }
    }
}

private struct NetflixVectorMark: View {
    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height) / 24.0
            let ox = (size.width - 24.0 * s) / 2.0
            let oy = (size.height - 24.0 * s) / 2.0
            let red = Color(red: 0.898, green: 0.035, blue: 0.078)

            ctx.fill(Path(CGRect(x: ox + 6 * s, y: oy + 3 * s, width: 3.4 * s, height: 18 * s)), with: .color(red.opacity(0.85)))
            ctx.fill(Path(CGRect(x: ox + 14.6 * s, y: oy + 3 * s, width: 3.4 * s, height: 18 * s)), with: .color(red.opacity(0.85)))

            var diag = Path()
            diag.move(to: CGPoint(x: ox + 6 * s, y: oy + 3 * s))
            diag.addLine(to: CGPoint(x: ox + 9.4 * s, y: oy + 3 * s))
            diag.addLine(to: CGPoint(x: ox + 18 * s, y: oy + 21 * s))
            diag.addLine(to: CGPoint(x: ox + 14.6 * s, y: oy + 21 * s))
            diag.closeSubpath()
            ctx.fill(diag, with: .color(red))
        }
    }
}

private struct YouTubeVectorMark: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = w * 0.72
            let oy = (size.height - h) / 2.0
            let rect = CGRect(x: 0, y: oy, width: w, height: h)
            ctx.fill(Path(roundedRect: rect, cornerRadius: h * 0.28), with: .color(Color(red: 1.0, green: 0.0, blue: 0.0)))

            var tri = Path()
            tri.move(to: CGPoint(x: w * 0.41, y: oy + h * 0.28))
            tri.addLine(to: CGPoint(x: w * 0.67, y: oy + h * 0.50))
            tri.addLine(to: CGPoint(x: w * 0.41, y: oy + h * 0.72))
            tri.closeSubpath()
            ctx.fill(tri, with: .color(.white))
        }
    }
}

// MARK: - Social Media & Messaging Vector Marks

private struct BadgeLetterMark: View {
    let bg: Color
    let text: String
    let isCircle: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            if isCircle {
                Circle().fill(bg)
            } else {
                RoundedRectangle(cornerRadius: size * 0.24, style: .continuous).fill(bg)
            }
            Text(text)
                .font(.system(size: size * (text.count > 1 ? 0.56 : 0.72), weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .offset(y: text == "f" ? size * 0.06 : 0)
        }
    }
}

private struct XTwitterMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.black)
            Canvas { ctx, size in
                let s = min(size.width, size.height)
                let p = s * 0.24
                let w = s - p * 2
                let stroke = StrokeStyle(lineWidth: max(s * 0.12, 1.5), lineCap: .round)
                var path = Path()
                path.move(to: CGPoint(x: p, y: p))
                path.addLine(to: CGPoint(x: p + w, y: p + w))
                path.move(to: CGPoint(x: p + w, y: p))
                path.addLine(to: CGPoint(x: p, y: p + w))
                ctx.stroke(path, with: .color(.white), style: stroke)
            }
        }
    }
}

private struct InstagramVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.99, green: 0.78, blue: 0.28),
                            Color(red: 0.96, green: 0.31, blue: 0.29),
                            Color(red: 0.76, green: 0.16, blue: 0.65),
                            Color(red: 0.38, green: 0.24, blue: 0.85)
                        ],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                ZStack {
                    RoundedRectangle(cornerRadius: s * 0.20, style: .continuous)
                        .strokeBorder(.white, lineWidth: max(s * 0.085, 1.1))
                        .frame(width: s * 0.66, height: s * 0.66)
                    Circle()
                        .strokeBorder(.white, lineWidth: max(s * 0.085, 1.1))
                        .frame(width: s * 0.30, height: s * 0.30)
                    Circle()
                        .fill(.white)
                        .frame(width: max(s * 0.10, 1.8), height: max(s * 0.10, 1.8))
                        .offset(x: s * 0.18, y: -s * 0.18)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct RedditVectorMark: View {
    var body: some View {
        ZStack {
            Circle().fill(Color(red: 1.0, green: 0.27, blue: 0.0))
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                ZStack {
                    Capsule()
                        .fill(.white)
                        .frame(width: s * 0.62, height: s * 0.44)
                        .offset(y: s * 0.05)
                    Circle().fill(Color(red: 1.0, green: 0.27, blue: 0.0))
                        .frame(width: s * 0.11, height: s * 0.11)
                        .offset(x: -s * 0.13, y: s * 0.03)
                    Circle().fill(Color(red: 1.0, green: 0.27, blue: 0.0))
                        .frame(width: s * 0.11, height: s * 0.11)
                        .offset(x: s * 0.13, y: s * 0.03)
                    Circle().fill(.white)
                        .frame(width: s * 0.11, height: s * 0.11)
                        .offset(x: s * 0.18, y: -s * 0.24)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct DiscordVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color(red: 0.345, green: 0.396, blue: 0.949))
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                ZStack {
                    RoundedRectangle(cornerRadius: s * 0.22, style: .continuous)
                        .fill(.white)
                        .frame(width: s * 0.68, height: s * 0.44)
                    Circle().fill(Color(red: 0.345, green: 0.396, blue: 0.949))
                        .frame(width: s * 0.14, height: s * 0.14)
                        .offset(x: -s * 0.13, y: s * 0.01)
                    Circle().fill(Color(red: 0.345, green: 0.396, blue: 0.949))
                        .frame(width: s * 0.14, height: s * 0.14)
                        .offset(x: s * 0.13, y: s * 0.01)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct TelegramVectorMark: View {
    var body: some View {
        ZStack {
            Circle().fill(Color(red: 0.149, green: 0.647, blue: 0.894))
            Image(systemName: "paperplane.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.white)
                .padding(3.5)
                .offset(x: -0.5, y: 0.5)
        }
    }
}

private struct WhatsAppVectorMark: View {
    var body: some View {
        ZStack {
            Circle().fill(Color(red: 0.145, green: 0.827, blue: 0.400))
            Image(systemName: "phone.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.white)
                .padding(4)
        }
    }
}

private struct SnapchatVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color(red: 1.0, green: 0.988, blue: 0.0))
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                Path { p in
                    p.move(to: CGPoint(x: s * 0.50, y: s * 0.22))
                    p.addQuadCurve(to: CGPoint(x: s * 0.68, y: s * 0.44), control: CGPoint(x: s * 0.69, y: s * 0.22))
                    p.addLine(to: CGPoint(x: s * 0.72, y: s * 0.64))
                    p.addQuadCurve(to: CGPoint(x: s * 0.50, y: s * 0.76), control: CGPoint(x: s * 0.66, y: s * 0.76))
                    p.addQuadCurve(to: CGPoint(x: s * 0.28, y: s * 0.64), control: CGPoint(x: s * 0.34, y: s * 0.76))
                    p.addLine(to: CGPoint(x: s * 0.32, y: s * 0.44))
                    p.addQuadCurve(to: CGPoint(x: s * 0.50, y: s * 0.22), control: CGPoint(x: s * 0.31, y: s * 0.22))
                }
                .fill(.white)
                .overlay(
                    Path { p in
                        p.move(to: CGPoint(x: s * 0.50, y: s * 0.22))
                        p.addQuadCurve(to: CGPoint(x: s * 0.68, y: s * 0.44), control: CGPoint(x: s * 0.69, y: s * 0.22))
                        p.addLine(to: CGPoint(x: s * 0.72, y: s * 0.64))
                        p.addQuadCurve(to: CGPoint(x: s * 0.50, y: s * 0.76), control: CGPoint(x: s * 0.66, y: s * 0.76))
                        p.addQuadCurve(to: CGPoint(x: s * 0.28, y: s * 0.64), control: CGPoint(x: s * 0.34, y: s * 0.76))
                        p.addLine(to: CGPoint(x: s * 0.32, y: s * 0.44))
                        p.addQuadCurve(to: CGPoint(x: s * 0.50, y: s * 0.22), control: CGPoint(x: s * 0.31, y: s * 0.22))
                    }
                    .stroke(.black, lineWidth: max(s * 0.06, 1.0))
                )
            }
        }
    }
}

private struct TikTokVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.black)
            Image(systemName: "music.note")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color(red: 0.145, green: 0.957, blue: 0.933))
                .padding(3.8)
                .offset(x: -0.9, y: -0.4)
            Image(systemName: "music.note")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Color(red: 0.996, green: 0.173, blue: 0.333))
                .padding(3.8)
                .offset(x: 0.9, y: 0.4)
            Image(systemName: "music.note")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.white)
                .padding(3.8)
        }
    }
}

private struct ThreadsVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.black)
            Image(systemName: "at")
                .resizable()
                .scaledToFit()
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(3.5)
        }
    }
}

private struct TwitchVectorMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color(red: 0.569, green: 0.275, blue: 1.0))
            GeometryReader { geo in
                let s = min(geo.size.width, geo.size.height)
                ZStack {
                    RoundedRectangle(cornerRadius: s * 0.10, style: .continuous)
                        .fill(.white)
                        .frame(width: s * 0.54, height: s * 0.48)
                        .offset(y: -s * 0.04)
                    Rectangle()
                        .fill(Color(red: 0.569, green: 0.275, blue: 1.0))
                        .frame(width: max(s * 0.08, 1.3), height: s * 0.18)
                        .offset(x: -s * 0.09, y: -s * 0.05)
                    Rectangle()
                        .fill(Color(red: 0.569, green: 0.275, blue: 1.0))
                        .frame(width: max(s * 0.08, 1.3), height: s * 0.18)
                        .offset(x: s * 0.09, y: -s * 0.05)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
