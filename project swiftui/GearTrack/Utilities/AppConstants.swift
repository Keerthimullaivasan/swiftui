import CoreGraphics
import Foundation

/// Application-wide configuration, layout tokens, and persistence keys.
enum AppConstants {
    static let appName = "GearTrack"
    static let appSubtitle = "Sports Gear & Locker Equipment Tracker"
    static let appVersion = "1.0.0"

    enum Layout {
        static let screenPadding: CGFloat = 16
        static let cardCornerRadius: CGFloat = 18
        static let controlCornerRadius: CGFloat = 14
        static let smallCornerRadius: CGFloat = 10
        static let cardShadowRadius: CGFloat = 10
        static let cardShadowY: CGFloat = 4
        static let bottomBarHeight: CGFloat = 76
    }

    enum StorageKeys {
        static let userProfile = "geartrack.user.profile"
        static let biometricEnabled = "geartrack.auth.biometric_enabled"
        static let hasSeededInitialData = "geartrack.data.seeded_v1"
        static let savedPasswordHash = "geartrack.auth.password"
    }

    enum Validation {
        static let minimumPasswordLength = 6
        static let maxImageDimension: CGFloat = 800
        static let imageCompressionQuality: CGFloat = 0.72
    }

    enum DemoAccount {
        static let defaultName = "Alex Mercer"
        static let defaultEmail = "coach@geartrack.app"
        static let defaultRole = "Athletic Equipment Manager"
        static let defaultPassword = "GearTrack123"
    }
}
