import Foundation
import SwiftData

/// Persistent sports equipment entity managed by GearTrack.
@Model
final class SportsGear {
    @Attribute(.unique) var id: UUID
    var name: String
    var categoryRawValue: String
    var conditionRawValue: String
    var storageLocation: String
    var lockerNumber: String
    var purchaseDate: Date
    var brand: String
    var specifications: String
    var maintenanceNotes: String
    @Attribute(.externalStorage) var imageData: Data?
    var createdAt: Date
    var updatedAt: Date

    var locker: LockerLocation?

    init(
        id: UUID = UUID(),
        name: String,
        category: SportCategory,
        condition: GearCondition = .ready,
        storageLocation: String,
        lockerNumber: String,
        purchaseDate: Date = Date(),
        brand: String = "",
        specifications: String = "",
        maintenanceNotes: String = "",
        imageData: Data? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        locker: LockerLocation? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryRawValue = category.rawValue
        self.conditionRawValue = condition.rawValue
        self.storageLocation = storageLocation
        self.lockerNumber = lockerNumber
        self.purchaseDate = purchaseDate
        self.brand = brand
        self.specifications = specifications
        self.maintenanceNotes = maintenanceNotes
        self.imageData = imageData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.locker = locker
    }

    /// Typed sport category backed by `categoryRawValue` for SwiftData compatibility.
    var category: SportCategory {
        get { SportCategory(rawValue: categoryRawValue) ?? .cricket }
        set { categoryRawValue = newValue.rawValue }
    }

    /// Typed condition status backed by `conditionRawValue`.
    var condition: GearCondition {
        get { GearCondition(rawValue: conditionRawValue) ?? .ready }
        set { conditionRawValue = newValue.rawValue }
    }

    /// Formatted locker summary combining storage location and locker number.
    var fullLockerLabel: String {
        if lockerNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return storageLocation
        }
        return "\(storageLocation) • #\(lockerNumber)"
    }
}
