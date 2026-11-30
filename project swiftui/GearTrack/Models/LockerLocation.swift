import Foundation
import SwiftData

/// Persistent storage locker location that holds sports gear records.
@Model
final class LockerLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var lockerNumber: String
    var buildingZone: String
    var capacity: Int
    var notes: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \SportsGear.locker)
    var gearItems: [SportsGear] = []

    init(
        id: UUID = UUID(),
        name: String,
        lockerNumber: String,
        buildingZone: String = "Main Complex",
        capacity: Int = 12,
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.lockerNumber = lockerNumber
        self.buildingZone = buildingZone
        self.capacity = max(1, capacity)
        self.notes = notes
        self.createdAt = createdAt
    }

    /// Combined display string such as "Turf Pavilion • #A-101".
    var displayTitle: String {
        "\(name) • #\(lockerNumber)"
    }

    /// Number of gear items currently assigned to this locker.
    var itemCount: Int {
        gearItems.count
    }

    /// Utilization ratio clamped between 0 and 1.
    var utilizationRatio: Double {
        guard capacity > 0 else { return 0 }
        return min(1.0, Double(itemCount) / Double(capacity))
    }
}
