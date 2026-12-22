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
            drawCalendar(at: iconOrigin, size: iconSize, strokeColor: fgColor, alert: alert)

            if let dotColor {
                let dotRect = NSRect(x: iconOrigin.x + iconSize - 4.2, y: iconOrigin.y + iconSize - 4.2, width: 5.5, height: 5.5)
                dotColor.setFill()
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

    private static func drawCalendar(at origin: NSPoint, size: CGFloat, strokeColor: NSColor, alert: Bool) {
        let s = size / 20.0
        strokeColor.setStroke()
        strokeColor.setFill()

        let rect = NSRect(
            x: origin.x + 2.5 * s,
            y: origin.y + 3.5 * s,
            width: 15.0 * s,
            height: 12.5 * s
        )
        let box = NSBezierPath(roundedRect: rect, xRadius: 3.0 * s, yRadius: 3.0 * s)
        box.lineWidth = 1.65 * s
        box.stroke()

        let lines = NSBezierPath()
        lines.lineWidth = 1.65 * s
        lines.lineCapStyle = .round
        // Top lugs
        lines.move(to: NSPoint(x: origin.x + 6.5 * s, y: origin.y + 15.0 * s))
        lines.line(to: NSPoint(x: origin.x + 6.5 * s, y: origin.y + 17.5 * s))
        lines.move(to: NSPoint(x: origin.x + 13.5 * s, y: origin.y + 15.0 * s))
        lines.line(to: NSPoint(x: origin.x + 13.5 * s, y: origin.y + 17.5 * s))
        // Header divider
        lines.move(to: NSPoint(x: origin.x + 2.5 * s, y: origin.y + 11.8 * s))
        lines.line(to: NSPoint(x: origin.x + 17.5 * s, y: origin.y + 11.8 * s))
        lines.stroke()

        if alert {
            let bang = NSBezierPath()
            bang.lineWidth = 1.65 * s
            bang.lineCapStyle = .round
            bang.move(to: NSPoint(x: origin.x + 10.0 * s, y: origin.y + 7.4 * s))
            bang.line(to: NSPoint(x: origin.x + 10.0 * s, y: origin.y + 9.8 * s))
            bang.stroke()
            NSBezierPath(ovalIn: NSRect(x: origin.x + 9.1 * s, y: origin.y + 5.0 * s, width: 1.8 * s, height: 1.8 * s)).fill()
        } else {
            NSBezierPath(ovalIn: NSRect(x: origin.x + 8.5 * s, y: origin.y + 6.2 * s, width: 3.0 * s, height: 3.0 * s)).fill()
        }
    }
}
