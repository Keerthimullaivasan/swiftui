import SwiftUI

/// Tracks operational availability and maintenance state of a gear item.
enum GearCondition: String, Codable, CaseIterable, Identifiable, Hashable {
    case ready = "Ready"
    case needsRepair = "Needs Repair"
    case loanedOut = "Loaned Out"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var descriptionText: String {
        switch self {
        case .ready:
            return "Equipment is inspected and available for immediate use."
        case .needsRepair:
            return "Equipment requires maintenance, servicing, or repair."
        case .loanedOut:
            return "Equipment is currently checked out or borrowed."
        }
    }

    var badgeColor: Color {
        switch self {
        case .ready:
            return AppColors.statusReady
        case .needsRepair:
            return AppColors.statusRepair
        case .loanedOut:
            return AppColors.statusLoaned
        }
    }

    var backgroundTint: Color {
        switch self {
        case .ready:
            return AppColors.statusReadyBackground
        case .needsRepair:
            return AppColors.statusRepairBackground
        case .loanedOut:
            return AppColors.statusLoanedBackground
        }
    }

    var sfSymbol: String {
        switch self {
        case .ready:
            return "checkmark.circle.fill"
        case .needsRepair:
            return "wrench.and.screwdriver.fill"
        case .loanedOut:
            return "arrow.up.right.circle.fill"
        }
    }
}
