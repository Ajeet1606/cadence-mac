import AppKit
import SwiftUI

/// Renders the compact macOS menu bar item across all 4 contextual states.
enum MenuBarStatusRenderer {
    static func render(state: MenuBarIndicatorState, showBadge: Bool) -> NSImage {
        let effectiveState: MenuBarIndicatorState = showBadge ? state : .normal

        switch effectiveState {
        case .normal:
            return renderCalendarIcon(alert: false, dotColor: nil, text: nil, bgColor: nil, fgColor: .labelColor, template: true)
        case .upcoming(let count):
            return renderCalendarIcon(
                alert: false,
                dotColor: CadenceTheme.dynamicNSColor(light: 0x9A5B00, dark: 0xFCD34D),
                text: "\(count) due soon",
                bgColor: CadenceTheme.dynamicNSColor(light: 0xFEF0C7, dark: 0x422A08).withAlphaComponent(0.9),
                fgColor: CadenceTheme.dynamicNSColor(light: 0x6B3F00, dark: 0xFDE68A),
                template: false
            )
        case .urgent(_, let label):
            return renderCalendarIcon(
                alert: true,
                dotColor: nil,
                text: label,
                bgColor: CadenceTheme.dynamicNSColor(light: 0xFFDAD6, dark: 0x5B1214),
                fgColor: CadenceTheme.dynamicNSColor(light: 0x93000A, dark: 0xFFDAD6),
                template: false
            )
        case .overdue(let count):
            return renderCalendarIcon(
                alert: true,
                dotColor: nil,
                text: "\(count) overdue",
                bgColor: CadenceTheme.dynamicNSColor(light: 0xBA1A1A, dark: 0x5B1214),
                fgColor: CadenceTheme.dynamicNSColor(light: 0xFFFFFF, dark: 0xFFDAD6),
                template: false
            )
        }
    }

    private static func renderCalendarIcon(
        alert: Bool,
        dotColor: NSColor?,
        text: String?,
        bgColor: NSColor?,
        fgColor: NSColor,
        template: Bool
    ) -> NSImage {
        let height: CGFloat = 20
        let iconSize: CGFloat = 14
        let hPad: CGFloat = text == nil ? 3 : 7
        let gap: CGFloat = text == nil ? 0 : 5

        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .medium),
            .foregroundColor: fgColor
        ]
        let textSize = text.map { ($0 as NSString).size(withAttributes: attrs) } ?? .zero
        let width = hPad + iconSize + gap + textSize.width + hPad

        let image = NSImage(size: NSSize(width: ceil(width), height: height), flipped: false) { rect in
            if let bg = bgColor {
                let pillRect = rect.insetBy(dx: 0.5, dy: 1.0)
                let pillPath = NSBezierPath(roundedRect: pillRect, xRadius: 5, yRadius: 5)
                bg.setFill()
                pillPath.fill()
            }

            let iconOrigin = NSPoint(x: hPad, y: (rect.height - iconSize) / 2.0)
            drawLogoMark(at: iconOrigin, size: iconSize, tintColor: fgColor, template: template)

            if let dotColor {
                let dotRect = NSRect(x: iconOrigin.x + iconSize - 4.0, y: iconOrigin.y + iconSize - 4.0, width: 5.2, height: 5.2)
                dotColor.setFill()
                NSBezierPath(ovalIn: dotRect).fill()
            } else if alert {
                let dotRect = NSRect(x: iconOrigin.x + iconSize - 3.6, y: iconOrigin.y + iconSize - 3.6, width: 4.6, height: 4.6)
                fgColor.setFill()
                NSBezierPath(ovalIn: dotRect).fill()
            }

            if let text {
                let textRect = NSRect(
                    x: iconOrigin.x + iconSize + gap,
                    y: (rect.height - textSize.height) / 2.0 - 0.5,
                    width: textSize.width,
                    height: textSize.height
                )
                (text as NSString).draw(in: textRect, withAttributes: attrs)
            }
            return true
        }
        image.isTemplate = template
        return image
    }

    private static func drawLogoMark(at origin: NSPoint, size: CGFloat, tintColor: NSColor, template: Bool) {
        let targetRect = NSRect(x: origin.x, y: origin.y, width: size, height: size)

        if let src = CadenceLogoAsset.markImage {
            if template {
                src.draw(in: targetRect, from: .zero, operation: .sourceOver, fraction: 1.0)
                return
            }

            // Render tinted silhouette for amber/red pill states
            let tinted = NSImage(size: targetRect.size, flipped: false) { r in
                src.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1.0)
                tintColor.setFill()
                r.fill(using: .sourceIn)
                return true
            }
            tinted.draw(in: targetRect, from: .zero, operation: .sourceOver, fraction: 1.0)
            return
        }

        // Fallback SF Symbol if asset is missing
        if let sym = NSImage(systemSymbolName: "arrow.2.circlepath", accessibilityDescription: "Cadence") {
            let cfg = NSImage.SymbolConfiguration(pointSize: size * 0.9, weight: .semibold)
            let configured = sym.withSymbolConfiguration(cfg) ?? sym
            configured.draw(in: targetRect, from: .zero, operation: .sourceOver, fraction: 1.0)
        }
    }
}
