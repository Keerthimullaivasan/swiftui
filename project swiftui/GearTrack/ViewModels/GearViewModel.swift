import Foundation
import Observation
import SwiftData

/// Sorting strategies supported in `GearListView`.
enum GearSortOption: String, CaseIterable, Identifiable {
    case recentlyAdded = "Recently Added"
    case nameAscending = "Name A–Z"
    case purchaseDate = "Purchase Date"

    var id: String { rawValue }
}

/// Coordinates CRUD operations, sorting, condition updates, and error presentation for sports gear.
@Observable
final class GearViewModel {
    var sortOption: GearSortOption = .recentlyAdded
    var errorMessage: String?
    var showErrorAlert: Bool = false
    var gearPendingDeletion: SportsGear?
    var showDeleteConfirmation: Bool = false

    private let managementService: GearManagementService

    init(managementService: GearManagementService = GearManagementService()) {
        self.managementService = managementService
    }

    func sortedGear(_ items: [SportsGear]) -> [SportsGear] {
        switch sortOption {
        case .recentlyAdded:
            return items.sorted { $0.createdAt > $1.createdAt }
        case .nameAscending:
            return items.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .purchaseDate:
            return items.sorted { $0.purchaseDate > $1.purchaseDate }
        }
    }

    @discardableResult
    func addGear(_ input: GearFormInput, in context: ModelContext) -> Bool {
        do {
            try managementService.addGear(input, in: context)
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    @discardableResult
    func updateGear(_ gear: SportsGear, with input: GearFormInput, in context: ModelContext) -> Bool {
        do {
            try managementService.updateGear(gear, with: input, in: context)
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    func updateCondition(for gear: SportsGear, to condition: GearCondition, in context: ModelContext) {
        do {
            try managementService.updateCondition(for: gear, to: condition, in: context)
        } catch {
            presentError(error)
        }
    }

    func requestDelete(_ gear: SportsGear) {
        gearPendingDeletion = gear
        showDeleteConfirmation = true
    }

    @discardableResult
    func confirmDelete(in context: ModelContext) -> Bool {
        guard let target = gearPendingDeletion else {
            showDeleteConfirmation = false
            return false
        }
        defer {
            gearPendingDeletion = nil
            showDeleteConfirmation = false
        }
        do {
            try managementService.deleteGear(target, in: context)
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    func deleteGearDirectly(_ gear: SportsGear, in context: ModelContext) -> Bool {
        do {
            try managementService.deleteGear(gear, in: context)
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    private func presentError(_ error: Error) {
        errorMessage = error.localizedDescription
        showErrorAlert = true
    }
}
