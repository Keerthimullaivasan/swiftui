import Foundation
import Observation

/// Computes dynamic dashboard metrics, recent equipment, and maintenance alerts.
@Observable
final class DashboardViewModel {
    private let managementService: GearManagementService

    init(managementService: GearManagementService = GearManagementService()) {
        self.managementService = managementService
    }

    func stats(from items: [SportsGear]) -> DashboardStats {
        managementService.calculateStats(from: items)
    }

    func recentGear(from items: [SportsGear], limit: Int = 5) -> [SportsGear] {
        items
            .sorted { $0.createdAt > $1.createdAt }
            .prefix(limit)
            .map { $0 }
    }

    func maintenanceRequiredGear(from items: [SportsGear]) -> [SportsGear] {
        items
            .filter { $0.condition == .needsRepair }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func loanedOutGear(from items: [SportsGear]) -> [SportsGear] {
        items
            .filter { $0.condition == .loanedOut }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func attentionCount(from items: [SportsGear]) -> Int {
        items.filter { $0.condition == .needsRepair || $0.condition == .loanedOut }.count
    }
}
