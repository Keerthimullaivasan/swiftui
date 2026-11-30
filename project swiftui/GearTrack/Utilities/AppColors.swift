import SwiftUI

/// Centralized color palette and visual tokens for GearTrack.
enum AppColors {
    // MARK: - Brand Theme
    static let primaryNavy = Color(hex: 0x0B1D3A)
    static let secondaryNavy = Color(hex: 0x152E56)
    static let electricBlue = Color(hex: 0x1E88E5)
    static let electricBlueSoft = Color(hex: 0x1E88E5).opacity(0.12)
    static let limeGreen = Color(hex: 0x84CC16)
    static let limeGreenDark = Color(hex: 0x4D7C0F)
    static let limeGreenSoft = Color(hex: 0x84CC16).opacity(0.16)

    // MARK: - Surfaces & Text
    static let background = Color(hex: 0xF4F6FA)
    static let cardBackground = Color.white
    static let elevatedSurface = Color(hex: 0xEEF2F8)
    static let divider = Color(hex: 0xE2E8F0)
    static let textPrimary = Color(hex: 0x0F172A)
    static let textSecondary = Color(hex: 0x64748B)
    static let textOnDark = Color.white

    // MARK: - Condition Status Colors
    static let statusReady = Color(hex: 0x16A34A)
    static let statusReadyBackground = Color(hex: 0xDCFCE7)
    static let statusRepair = Color(hex: 0xDC2626)
    static let statusRepairBackground = Color(hex: 0xFEE2E2)
    static let statusLoaned = Color(hex: 0xEA580C)
    static let statusLoanedBackground = Color(hex: 0xFFEDD5)

    // MARK: - Gradients
    static let heroGradient = LinearGradient(
        colors: [primaryNavy, secondaryNavy],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let electricGradient = LinearGradient(
        colors: [electricBlue, Color(hex: 0x1565C0)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    /// Initializes a SwiftUI Color from a 24-bit RGB hexadecimal integer.
    init(hex: UInt, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}
