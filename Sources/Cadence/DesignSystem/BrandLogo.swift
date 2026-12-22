import SwiftUI

/// The Cadence calendar-dot app mark used in the popover header and brand badge.
struct CadenceMark: View {
    var color: Color = CadenceTheme.onPrimary
    var size: CGFloat = 16
    var showAlert: Bool = false

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = min(canvasSize.width, canvasSize.height) / 20.0
            let stroke = StrokeStyle(lineWidth: 1.7 * s, lineCap: .round, lineJoin: .round)

            let bodyRect = CGRect(x: 2.5 * s, y: 4.0 * s, width: 15.0 * s, height: 12.5 * s)
            ctx.stroke(Path(roundedRect: bodyRect, cornerRadius: 3.0 * s), with: .color(color), style: stroke)

            var lines = Path()
            lines.move(to: CGPoint(x: 6.5 * s, y: 2.5 * s))
            lines.addLine(to: CGPoint(x: 6.5 * s, y: 5.0 * s))
            lines.move(to: CGPoint(x: 13.5 * s, y: 2.5 * s))
            lines.addLine(to: CGPoint(x: 13.5 * s, y: 5.0 * s))
            lines.move(to: CGPoint(x: 2.5 * s, y: 8.2 * s))
            lines.addLine(to: CGPoint(x: 17.5 * s, y: 8.2 * s))
            ctx.stroke(lines, with: .color(color), style: stroke)

            if showAlert {
                var bang = Path()
                bang.move(to: CGPoint(x: 10.0 * s, y: 10.2 * s))
                bang.addLine(to: CGPoint(x: 10.0 * s, y: 12.6 * s))
                ctx.stroke(bang, with: .color(color), style: stroke)
                let dotRect = CGRect(x: 9.15 * s, y: 13.7 * s, width: 1.7 * s, height: 1.7 * s)
                ctx.fill(Path(ellipseIn: dotRect), with: .color(color))
            } else {
                let dotRect = CGRect(x: 8.5 * s, y: 10.7 * s, width: 3.0 * s, height: 3.0 * s)
                ctx.fill(Path(ellipseIn: dotRect), with: .color(color))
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
