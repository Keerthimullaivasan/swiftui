import SwiftUI

/// Supported sport categories for equipment classification and filtering.
enum SportCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case cricket = "Cricket"
    case football = "Football"
    case tennis = "Tennis"
    case cycling = "Cycling"
    case gym = "Gym"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var sfSymbol: String {
        switch self {
        case .cricket:
            return "figure.cricket"
        case .football:
            return "soccerball"
        case .tennis:
            return "tennis.racket"
        case .cycling:
            return "bicycle"
        case .gym:
            return "dumbbell.fill"
        }
    }

    var thumbnailAssetName: String {
        switch self {
        case .cricket:
            return "thumb_cricket"
        case .football:
            return "thumb_football"
        case .tennis:
            return "thumb_tennis"
        case .cycling:
            return "thumb_cycling"
        case .gym:
            return "thumb_gym"
        }
    }

    var accentColor: Color {
        switch self {
        case .cricket:
            return AppColors.limeGreenDark
        case .football:
            return AppColors.electricBlue
        case .tennis:
            return Color(hex: 0x65A30D)
        case .cycling:
            return Color(hex: 0x0284C7)
        case .gym:
            return AppColors.primaryNavy
        }
    }
}
