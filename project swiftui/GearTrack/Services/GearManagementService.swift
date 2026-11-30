import Foundation
import SwiftData

/// Aggregated statistics displayed on the Dashboard.
struct DashboardStats: Equatable {
    let totalGear: Int
    let readyCount: Int
    let needsMaintenanceCount: Int
    let loanedOutCount: Int
}

/// Validated payload for creating or updating a `SportsGear` item.
struct GearFormInput {
    var name: String
    var category: SportCategory?
    var storageLocation: String
    var lockerNumber: String
    var purchaseDate: Date
    var brand: String
    var specifications: String
    var maintenanceNotes: String
    var condition: GearCondition
    var imageData: Data?
    var selectedLocker: LockerLocation?
}

/// Validation and persistence errors for gear & locker management.
enum GearManagementError: LocalizedError {
    case emptyEquipmentName
    case missingSportCategory
    case missingLockerLocation
    case missingLockerNumber
    case emptyLockerName
    case duplicateLockerNumber(String)
    case recordNotFound
    case persistenceFailure(String)

    var errorDescription: String? {
        switch self {
        case .emptyEquipmentName:
            return "Please enter an equipment name."
        case .missingSportCategory:
            return "Please select a sport category."
        case .missingLockerLocation:
            return "Please enter or choose a storage location."
        case .missingLockerNumber:
            return "Please enter a locker number."
        case .emptyLockerName:
            return "Please enter a locker name."
        case .duplicateLockerNumber(let number):
            return "Locker #\(number) already exists. Please use a unique locker number."
        case .recordNotFound:
            return "This equipment record is no longer available."
        case .persistenceFailure(let detail):
            return "Could not save changes to local storage: \(detail)"
        }
    }
}

/// Service encapsulating validation, CRUD, locker linking, and statistics calculations.
final class GearManagementService {
    // MARK: - Dashboard Metrics

    func calculateStats(from items: [SportsGear]) -> DashboardStats {
        var ready = 0
        var repair = 0
        var loaned = 0

        for item in items {
            switch item.condition {
            case .ready:
                ready += 1
            case .needsRepair:
                repair += 1
            case .loanedOut:
                loaned += 1
            }
        }

        return DashboardStats(
            totalGear: items.count,
            readyCount: ready,
            needsMaintenanceCount: repair,
            loanedOutCount: loaned
        )
    }

    // MARK: - Validation

    func validateGearInput(_ input: GearFormInput) throws -> (
        name: String,
        category: SportCategory,
        location: String,
        lockerNumber: String
    ) {
        let trimmedName = input.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw GearManagementError.emptyEquipmentName
        }
        guard let category = input.category else {
            throw GearManagementError.missingSportCategory
        }

        let rawLocation = input.selectedLocker?.name ?? input.storageLocation
        let trimmedLocation = rawLocation.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLocation.isEmpty else {
            throw GearManagementError.missingLockerLocation
        }

        let rawNumber = input.selectedLocker?.lockerNumber ?? input.lockerNumber
        let trimmedNumber = rawNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedNumber.isEmpty else {
            throw GearManagementError.missingLockerNumber
        }

        return (trimmedName, category, trimmedLocation, trimmedNumber)
    }

    // MARK: - Gear CRUD

    @discardableResult
    func addGear(_ input: GearFormInput, in context: ModelContext) throws -> SportsGear {
        let validated = try validateGearInput(input)
        let resolvedLocker = resolveOrCreateLocker(
            selectedLocker: input.selectedLocker,
            locationName: validated.location,
            lockerNumber: validated.lockerNumber,
            in: context
        )

        let gear = SportsGear(
            name: validated.name,
            category: validated.category,
            condition: input.condition,
            storageLocation: resolvedLocker.name,
            lockerNumber: resolvedLocker.lockerNumber,
            purchaseDate: input.purchaseDate,
            brand: input.brand.trimmingCharacters(in: .whitespacesAndNewlines),
            specifications: input.specifications.trimmingCharacters(in: .whitespacesAndNewlines),
            maintenanceNotes: input.maintenanceNotes.trimmingCharacters(in: .whitespacesAndNewlines),
            imageData: input.imageData,
            createdAt: Date(),
            updatedAt: Date(),
            locker: resolvedLocker
        )

        context.insert(gear)
        try saveContext(context)
        return gear
    }

    func updateGear(_ gear: SportsGear, with input: GearFormInput, in context: ModelContext) throws {
        guard !gear.isDeleted else {
            throw GearManagementError.recordNotFound
        }

        let validated = try validateGearInput(input)
        let resolvedLocker = resolveOrCreateLocker(
            selectedLocker: input.selectedLocker,
            locationName: validated.location,
            lockerNumber: validated.lockerNumber,
            in: context
        )

        gear.name = validated.name
        gear.category = validated.category
        gear.condition = input.condition
        gear.storageLocation = resolvedLocker.name
        gear.lockerNumber = resolvedLocker.lockerNumber
        gear.purchaseDate = input.purchaseDate
        gear.brand = input.brand.trimmingCharacters(in: .whitespacesAndNewlines)
        gear.specifications = input.specifications.trimmingCharacters(in: .whitespacesAndNewlines)
        gear.maintenanceNotes = input.maintenanceNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        gear.imageData = input.imageData
        gear.locker = resolvedLocker
        gear.updatedAt = Date()

        try saveContext(context)
    }

    func updateCondition(for gear: SportsGear, to newCondition: GearCondition, in context: ModelContext) throws {
        guard !gear.isDeleted else {
            throw GearManagementError.recordNotFound
        }
        gear.condition = newCondition
        gear.updatedAt = Date()
        try saveContext(context)
    }

    func deleteGear(_ gear: SportsGear, in context: ModelContext) throws {
        let targetId = gear.id
        let descriptor = FetchDescriptor<SportsGear>(
            predicate: #Predicate { $0.id == targetId }
        )
        guard let existing = try context.fetch(descriptor).first else {
            throw GearManagementError.recordNotFound
        }
        context.delete(existing)
        try saveContext(context)
    }

    // MARK: - Locker Management

    @discardableResult
    func createLocker(
        name: String,
        lockerNumber: String,
        buildingZone: String,
        capacity: Int,
        notes: String,
        in context: ModelContext
    ) throws -> LockerLocation {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNumber = lockerNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { throw GearManagementError.emptyLockerName }
        guard !trimmedNumber.isEmpty else { throw GearManagementError.missingLockerNumber }

        let allLockers = (try? context.fetch(FetchDescriptor<LockerLocation>())) ?? []
        if allLockers.contains(where: { $0.lockerNumber.caseInsensitiveCompare(trimmedNumber) == .orderedSame }) {
            throw GearManagementError.duplicateLockerNumber(trimmedNumber)
        }

        let locker = LockerLocation(
            name: trimmedName,
            lockerNumber: trimmedNumber,
            buildingZone: buildingZone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "Main Complex"
                : buildingZone.trimmingCharacters(in: .whitespacesAndNewlines),
            capacity: max(1, capacity),
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        context.insert(locker)
        try saveContext(context)
        return locker
    }

    func updateLocker(
        _ locker: LockerLocation,
        name: String,
        lockerNumber: String,
        buildingZone: String,
        capacity: Int,
        notes: String,
        in context: ModelContext
    ) throws {
        guard !locker.isDeleted else { throw GearManagementError.recordNotFound }
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNumber = lockerNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { throw GearManagementError.emptyLockerName }
        guard !trimmedNumber.isEmpty else { throw GearManagementError.missingLockerNumber }

        let allLockers = (try? context.fetch(FetchDescriptor<LockerLocation>())) ?? []
        if allLockers.contains(where: {
            $0.id != locker.id && $0.lockerNumber.caseInsensitiveCompare(trimmedNumber) == .orderedSame
        }) {
            throw GearManagementError.duplicateLockerNumber(trimmedNumber)
        }

        locker.name = trimmedName
        locker.lockerNumber = trimmedNumber
        locker.buildingZone = buildingZone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Main Complex"
            : buildingZone.trimmingCharacters(in: .whitespacesAndNewlines)
        locker.capacity = max(1, capacity)
        locker.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        // Keep connected gear records synchronized when locker location or number changes.
        for item in locker.gearItems {
            item.storageLocation = trimmedName
            item.lockerNumber = trimmedNumber
            item.updatedAt = Date()
        }

        try saveContext(context)
    }

    func assignGear(_ gear: SportsGear, to locker: LockerLocation, in context: ModelContext) throws {
        guard !gear.isDeleted && !locker.isDeleted else {
            throw GearManagementError.recordNotFound
        }
        gear.locker = locker
        gear.storageLocation = locker.name
        gear.lockerNumber = locker.lockerNumber
        gear.updatedAt = Date()
        try saveContext(context)
    }

    func unassignGearFromLocker(_ gear: SportsGear, in context: ModelContext) throws {
        guard !gear.isDeleted else {
            throw GearManagementError.recordNotFound
        }
        gear.locker = nil
        gear.storageLocation = "Unassigned"
        gear.lockerNumber = "—"
        gear.updatedAt = Date()
        try saveContext(context)
    }

    func deleteLocker(_ locker: LockerLocation, in context: ModelContext) throws {
        let targetId = locker.id
        let descriptor = FetchDescriptor<LockerLocation>(
            predicate: #Predicate { $0.id == targetId }
        )
        guard let existing = try context.fetch(descriptor).first else {
            throw GearManagementError.recordNotFound
        }
        for item in existing.gearItems {
            item.locker = nil
            item.storageLocation = "Unassigned"
            item.lockerNumber = "—"
            item.updatedAt = Date()
        }
        context.delete(existing)
        try saveContext(context)
    }

    // MARK: - Helpers

    private func resolveOrCreateLocker(
        selectedLocker: LockerLocation?,
        locationName: String,
        lockerNumber: String,
        in context: ModelContext
    ) -> LockerLocation {
        if let selectedLocker, !selectedLocker.isDeleted {
            return selectedLocker
        }

        let existingLockers = (try? context.fetch(FetchDescriptor<LockerLocation>())) ?? []
        if let match = existingLockers.first(where: {
            $0.lockerNumber.caseInsensitiveCompare(lockerNumber) == .orderedSame
        }) {
            return match
        }

        let created = LockerLocation(
            name: locationName,
            lockerNumber: lockerNumber,
            buildingZone: "Equipment Wing"
        )
        context.insert(created)
        return created
    }

    private func saveContext(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            throw GearManagementError.persistenceFailure(error.localizedDescription)
        }
    }
}
