import SwiftUI

enum AleoTheme {
    // MARK: - Colors
    static let primaryOrange = Color(hex: "FF6B35")
    static let secondaryTeal = Color(hex: "2EC4B6")
    static let background = Color(hex: "0D0D0D")
    static let surface = Color(hex: "1A1A1A")
    static let surfaceElevated = Color(hex: "252525")
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "9CA3AF")
    static let textTertiary = Color(hex: "6B7280")
    static let destructive = Color(hex: "EF4444")
    static let success = Color(hex: "22C55E")
    static let warning = Color(hex: "F59E0B")

    // Recovery freshness colors
    static let freshGreen = Color(hex: "22C55E")
    static let moderateYellow = Color(hex: "F59E0B")
    static let fatiguedRed = Color(hex: "EF4444")

    // MARK: - Typography
    static let titleFont = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let headlineFont = Font.system(.headline, design: .rounded, weight: .semibold)
    static let subheadlineFont = Font.system(.subheadline, design: .rounded, weight: .medium)
    static let bodyFont = Font.system(.body, design: .default)
    static let captionFont = Font.system(.caption, design: .default, weight: .medium)
    static let statFont = Font.system(size: 36, weight: .bold, design: .rounded)

    // MARK: - Spacing
    static let spacingXS: CGFloat = 4
    static let spacingSM: CGFloat = 8
    static let spacingMD: CGFloat = 16
    static let spacingLG: CGFloat = 24
    static let spacingXL: CGFloat = 32

    // MARK: - Corner Radius
    static let cornerRadiusSM: CGFloat = 8
    static let cornerRadiusMD: CGFloat = 12
    static let cornerRadiusLG: CGFloat = 16
    static let cornerRadiusXL: CGFloat = 20

    // MARK: - Helpers
    static func freshnessColor(for value: Double) -> Color {
        switch value {
        case 70...100: return freshGreen
        case 40..<70: return moderateYellow
        default: return fatiguedRed
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
