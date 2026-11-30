import Foundation

/// Authenticated user profile stored locally for session and preferences.
struct User: Codable, Identifiable, Equatable {
    let id: UUID
    var fullName: String
    var email: String
    var roleTitle: String
    var memberSince: Date
    var biometricEnabled: Bool

    init(
        id: UUID = UUID(),
        fullName: String,
        email: String,
        roleTitle: String = AppConstants.DemoAccount.defaultRole,
        memberSince: Date = Date(),
        biometricEnabled: Bool = true
    ) {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.roleTitle = roleTitle
        self.memberSince = memberSince
        self.biometricEnabled = biometricEnabled
    }

    var firstName: String {
        fullName.split(separator: " ").first.map(String.init) ?? fullName
    }

    var initials: String {
        let letters = fullName
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        return letters.isEmpty ? "GT" : String(letters).uppercased()
    }

    static let defaultUser = User(
        fullName: AppConstants.DemoAccount.defaultName,
        email: AppConstants.DemoAccount.defaultEmail,
        roleTitle: AppConstants.DemoAccount.defaultRole,
        memberSince: Date(),
        biometricEnabled: true
    )
}
