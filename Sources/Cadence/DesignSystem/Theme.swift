import AppKit
import SwiftUI

enum CadenceTheme {
    // MARK: - Dynamic Color Helper

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }

    static func dynamicNSColor(light: UInt32, dark: UInt32) -> NSColor {
        NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        }
    }

    // MARK: - Brand & Semantic Colors

    static let primary = dynamic(light: 0x256A59, dark: 0x5ED4B2)
    static let onPrimary = dynamic(light: 0xFFFFFF, dark: 0x07382C)
    static let primaryContainer = dynamic(light: 0xACF0DB, dark: 0x144D3F)
    static let onPrimaryContainer = dynamic(light: 0x0E4D3E, dark: 0xB8F5E1)

    static let secondary = dynamic(light: 0x47645C, dark: 0x8EC2B2)
    static let secondaryContainer = dynamic(light: 0xDCE7E2, dark: 0x24302C)
    static let onSecondaryContainer = dynamic(light: 0x273833, dark: 0xDCE7E2)

    static let success = dynamic(light: 0x146C43, dark: 0x6EE7B7)
    static let successContainer = dynamic(light: 0xD1F4E0, dark: 0x0F3D2E)
    static let onSuccessContainer = dynamic(light: 0x0B462B, dark: 0xA7F3D0)

    static let warning = dynamic(light: 0x9A5B00, dark: 0xFCD34D)
    static let warningContainer = dynamic(light: 0xFEF0C7, dark: 0x422A08)
    static let onWarningContainer = dynamic(light: 0x6B3F00, dark: 0xFDE68A)

    static let error = dynamic(light: 0xBA1A1A, dark: 0xFFB4AB)
    static let onError = dynamic(light: 0xFFFFFF, dark: 0x690005)
    static let errorContainer = dynamic(light: 0xFFDAD6, dark: 0x5B1214)
    static let onErrorContainer = dynamic(light: 0x93000A, dark: 0xFFDAD6)

    // MARK: - Surface Stepping (Matches Light & Dark Stitch screens)

    static let surface = dynamic(light: 0xF6FAF7, dark: 0x101614)
    static let sidebarBackground = dynamic(light: 0xEFF5F1, dark: 0x171F1C)
    static let cardBackground = dynamic(light: 0xFFFFFF, dark: 0x171F1C)
    static let popoverBackground = dynamic(light: 0xFFFFFF, dark: 0x171F1C)
    static let tableHeaderBackground = dynamic(light: 0xEFF5F1, dark: 0x1C2522)
    static let rowHover = dynamic(light: 0xEFF5F1, dark: 0x1C2522)
    static let subtleContainer = dynamic(light: 0xE7EFEA, dark: 0x1C2522)
    static let containerHigh = dynamic(light: 0xDEE8E2, dark: 0x25302C)
    static let containerHighest = dynamic(light: 0xD5E0DA, dark: 0x2F3B36)

    static let onSurface = dynamic(light: 0x18201C, dark: 0xE3ECE7)
    static let onSurfaceVariant = dynamic(light: 0x4D5953, dark: 0xA2B1AA)
    static let outline = dynamic(light: 0x707D76, dark: 0x889790)
    static let outlineVariant = dynamic(light: 0xCFDAD4, dark: 0x2A3531)

    // MARK: - Corner Radii

    static let radiusSM: CGFloat = 6
    static let radiusDefault: CGFloat = 8
    static let radiusMD: CGFloat = 10
    static let radiusLG: CGFloat = 12
    static let radiusXL: CGFloat = 16

    // MARK: - Spacing

    static let spaceXS: CGFloat = 4
    static let spaceSM: CGFloat = 8
    static let spaceMD: CGFloat = 12
    static let spaceLG: CGFloat = 16
    static let spaceXL: CGFloat = 24
    static let spaceSection: CGFloat = 32

    // MARK: - Urgency Colors

    static func badgeColors(for urgency: UrgencyLevel) -> (bg: Color, fg: Color) {
        switch urgency {
        case .overdue, .urgent:
            return (errorContainer, onErrorContainer)
        case .approaching:
            return (warningContainer, onWarningContainer)
        case .healthy:
            return (successContainer, onSuccessContainer)
        case .inactive:
            return (containerHigh, onSurfaceVariant)
        }
    }
}

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(srgbRed: r, green: g, blue: b, alpha: alpha)
    }
}
