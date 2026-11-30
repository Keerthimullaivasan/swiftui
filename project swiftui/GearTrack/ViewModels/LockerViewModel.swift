import Foundation
import Observation
import SwiftData

/// Coordinates locker creation, location editing, gear assignment, and deletion.
@Observable
final class LockerViewModel {
    var errorMessage: String?
    var showErrorAlert: Bool = false

    private let managementService: GearManagementService

    init(managementService: GearManagementService = GearManagementService()) {
        self.managementService = managementService
    }

    func sortedLockers(_ lockers: [LockerLocation]) -> [LockerLocation] {
        lockers.sorted {
            $0.lockerNumber.localizedCaseInsensitiveCompare($1.lockerNumber) == .orderedAscending
        }
    }

    @discardableResult
    func createLocker(
        name: String,
        lockerNumber: String,
        buildingZone: String,
        capacity: Int,
        notes: String,
        in context: ModelContext
    ) -> Bool {
        do {
            try managementService.createLocker(
                name: name,
                lockerNumber: lockerNumber,
                buildingZone: buildingZone,
                capacity: capacity,
                notes: notes,
                in: context
            )
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    @discardableResult
    func updateLocker(
        _ locker: LockerLocation,
        name: String,
        lockerNumber: String,
        buildingZone: String,
        capacity: Int,
        notes: String,
        in context: ModelContext
    ) -> Bool {
        do {
            try managementService.updateLocker(
                locker,
                name: name,
                lockerNumber: lockerNumber,
                buildingZone: buildingZone,
                capacity: capacity,
                notes: notes,
                in: context
            )
            return true
        } catch {
            presentError(error)
            return false
        }
    }

    func assignGear(_ gear: SportsGear, to locker: LockerLocation, in context: ModelContext) {
        do {
            try managementService.assignGear(gear, to: locker, in: context)
        } catch {
            presentError(error)
        }
    }

    func unassignGear(_ gear: SportsGear, in context: ModelContext) {
        do {
            try managementService.unassignGearFromLocker(gear, in: context)
        } catch {
            presentError(error)
        }
    }

    @discardableResult
    func deleteLocker(_ locker: LockerLocation, in context: ModelContext) -> Bool {
        do {
            try managementService.deleteLocker(locker, in: context)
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
