import Foundation
import Observation

/// Top-level navigation destinations inside the authenticated shell.
enum AppTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case gear = "Gear"
    case lockers = "Lockers"
    case profile = "Profile"

    var id: String { rawValue }

    var sfSymbol: String {
        switch self {
        case .home: return "house.fill"
        case .gear: return "sportscourt.fill"
        case .lockers: return "archivebox.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

/// Shared application session state injected via SwiftUI environment.
@Observable
final class AppState {
    var isAuthenticated: Bool = false
    var selectedTab: AppTab = .home
    var currentUser: User
    var pendingConditionFilter: GearCondition?
    var pendingCategoryFilter: SportCategory?

    init(storageService: StorageService = .shared) {
        self.currentUser = storageService.loadUser()
    }

    /// Jumps directly to the Gear tab with an optional condition or category pre-filter.
    func navigateToGear(condition: GearCondition? = nil, category: SportCategory? = nil) {
        pendingConditionFilter = condition
        pendingCategoryFilter = category
        selectedTab = .gear
    }
}
