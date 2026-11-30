import Foundation
import SwiftData
import UIKit

/// Manages SwiftData model containers, UserDefaults user settings, image compression, and first-launch seeding.
final class StorageService {
    static let shared = StorageService()

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - SwiftData Container

    static func makeModelContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            SportsGear.self,
            LockerLocation.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    // MARK: - User Profile & Auth Preferences

    func loadUser() -> User {
        guard
            let data = defaults.data(forKey: AppConstants.StorageKeys.userProfile),
            let decoded = try? JSONDecoder().decode(User.self, from: data)
        else {
            let initial = User.defaultUser
            saveUser(initial)
            return initial
        }
        return decoded
    }

    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            defaults.set(encoded, forKey: AppConstants.StorageKeys.userProfile)
        }
        defaults.set(user.biometricEnabled, forKey: AppConstants.StorageKeys.biometricEnabled)
    }

    func isBiometricEnabled() -> Bool {
        if defaults.object(forKey: AppConstants.StorageKeys.biometricEnabled) == nil {
            return true
        }
        return defaults.bool(forKey: AppConstants.StorageKeys.biometricEnabled)
    }

    func setBiometricEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: AppConstants.StorageKeys.biometricEnabled)
        var user = loadUser()
        user.biometricEnabled = enabled
        saveUser(user)
    }

    func validateCredentials(email: String, password: String) -> Bool {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let savedUser = loadUser()
        let storedPassword = defaults.string(forKey: AppConstants.StorageKeys.savedPasswordHash)
            ?? AppConstants.DemoAccount.defaultPassword

        let emailMatches = normalizedEmail == savedUser.email.lowercased()
            || normalizedEmail == AppConstants.DemoAccount.defaultEmail.lowercased()
        return emailMatches && password == storedPassword
    }

    // MARK: - Lightweight Image Persistence

    func compressImageData(_ rawData: Data) -> Data? {
        guard let image = UIImage(data: rawData) else { return nil }
        let maxDim = AppConstants.Validation.maxImageDimension
        let size = image.size
        let scale = min(1.0, maxDim / max(size.width, size.height, 1))
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: AppConstants.Validation.imageCompressionQuality)
    }

    // MARK: - First-Launch Sample Seeding

    /// Seeds initial sample lockers and gear only on the very first launch so users can freely edit or delete everything.
    @MainActor
    func seedInitialDataIfNeeded(context: ModelContext) {
        guard !defaults.bool(forKey: AppConstants.StorageKeys.hasSeededInitialData) else {
            return
        }

        let existingGear = (try? context.fetch(FetchDescriptor<SportsGear>())) ?? []
        let existingLockers = (try? context.fetch(FetchDescriptor<LockerLocation>())) ?? []
        guard existingGear.isEmpty && existingLockers.isEmpty else {
            defaults.set(true, forKey: AppConstants.StorageKeys.hasSeededInitialData)
            return
        }

        let lockerA = LockerLocation(
            name: "Main Turf Pavilion",
            lockerNumber: "A-101",
            buildingZone: "North Field Wing",
            capacity: 12,
            notes: "Cricket and football match-day kit storage."
        )
        let lockerB = LockerLocation(
            name: "Court Side Annex",
            lockerNumber: "B-204",
            buildingZone: "Racquet Center",
            capacity: 10,
            notes: "Tennis rackets, string reels, and court balls."
        )
        let lockerC = LockerLocation(
            name: "Performance Lab",
            lockerNumber: "C-108",
            buildingZone: "Indoor Conditioning Bay",
            capacity: 14,
            notes: "Cycling gear and strength training equipment."
        )
        let lockerD = LockerLocation(
            name: "Away Kit Room",
            lockerNumber: "D-302",
            buildingZone: "South Transit Gate",
            capacity: 8,
            notes: "Reserved for upcoming tournament travel packs."
        )

        [lockerA, lockerB, lockerC, lockerD].forEach { context.insert($0) }

        let now = Date()
        let calendar = Calendar.current
        func daysAgo(_ days: Int) -> Date {
            calendar.date(byAdding: .day, value: -days, to: now) ?? now
        }

        let sampleGear: [SportsGear] = [
            SportsGear(
                name: "Pro English Willow Bat",
                category: .cricket,
                condition: .ready,
                storageLocation: lockerA.name,
                lockerNumber: lockerA.lockerNumber,
                purchaseDate: daysAgo(14),
                brand: "Kookaburra",
                specifications: "Grade 1 Willow • 2 lb 9 oz • Short Handle",
                maintenanceNotes: "Knocked-in and oiled; anti-scuff sheet intact.",
                createdAt: daysAgo(1),
                updatedAt: daysAgo(1),
                locker: lockerA
            ),
            SportsGear(
                name: "Match Pro Football Kit",
                category: .football,
                condition: .ready,
                storageLocation: lockerA.name,
                lockerNumber: lockerA.lockerNumber,
                purchaseDate: daysAgo(32),
                brand: "Nike",
                specifications: "FIFA Quality Pro Size 5 • 6-Ball Mesh Pack",
                maintenanceNotes: "Inflated to 10 PSI; valves checked.",
                createdAt: daysAgo(2),
                updatedAt: daysAgo(2),
                locker: lockerA
            ),
            SportsGear(
                name: "Carbon Aero Tennis Racket",
                category: .tennis,
                condition: .needsRepair,
                storageLocation: lockerB.name,
                lockerNumber: lockerB.lockerNumber,
                purchaseDate: daysAgo(90),
                brand: "Wilson",
                specifications: "305g • 16x19 String Pattern • Grip L3",
                maintenanceNotes: "Needs fresh polyester restringing at 54 lbs and new overgrip.",
                createdAt: daysAgo(3),
                updatedAt: daysAgo(1),
                locker: lockerB
            ),
            SportsGear(
                name: "Road Endurance Helmet",
                category: .cycling,
                condition: .ready,
                storageLocation: lockerC.name,
                lockerNumber: lockerC.lockerNumber,
                purchaseDate: daysAgo(45),
                brand: "Specialized",
                specifications: "MIPS Air • Size M • Matte Navy",
                maintenanceNotes: "Pads washed; retention dial verified.",
                createdAt: daysAgo(4),
                updatedAt: daysAgo(4),
                locker: lockerC
            ),
            SportsGear(
                name: "Olympic Hex Dumbbell Pair",
                category: .gym,
                condition: .ready,
                storageLocation: lockerC.name,
                lockerNumber: lockerC.lockerNumber,
                purchaseDate: daysAgo(120),
                brand: "Rogue",
                specifications: "20 kg Pair • Knurled Chrome Handle",
                maintenanceNotes: "Rubber collars clean and tight.",
                createdAt: daysAgo(5),
                updatedAt: daysAgo(5),
                locker: lockerC
            ),
            SportsGear(
                name: "Wicket Keeping Gloves & Pads",
                category: .cricket,
                condition: .loanedOut,
                storageLocation: lockerA.name,
                lockerNumber: lockerA.lockerNumber,
                purchaseDate: daysAgo(60),
                brand: "Gray-Nicolls",
                specifications: "Senior Pro • Chamois Palm",
                maintenanceNotes: "Loaned to varsity squad for weekend fixtures.",
                createdAt: daysAgo(6),
                updatedAt: daysAgo(2),
                locker: lockerA
            ),
            SportsGear(
                name: "Clip-In Cycling Shoes",
                category: .cycling,
                condition: .needsRepair,
                storageLocation: lockerC.name,
                lockerNumber: lockerC.lockerNumber,
                purchaseDate: daysAgo(150),
                brand: "Shimano",
                specifications: "EU 43 • Carbon Sole • BOA Dial",
                maintenanceNotes: "Right SPD-SL cleat worn down; replacement required.",
                createdAt: daysAgo(7),
                updatedAt: daysAgo(3),
                locker: lockerC
            )
        ]

        sampleGear.forEach { context.insert($0) }

        do {
            try context.save()
            defaults.set(true, forKey: AppConstants.StorageKeys.hasSeededInitialData)
        } catch {
            // If initial save fails, leave seeded flag false so it can retry cleanly.
        }
    }
}
