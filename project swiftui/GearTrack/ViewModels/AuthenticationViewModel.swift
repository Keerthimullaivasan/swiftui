import Foundation
import Observation

/// Coordinates email/password validation, Face ID / Touch ID authentication, and logout.
@Observable
final class AuthenticationViewModel {
    var email: String = ""
    var password: String = ""
    var isAuthenticating: Bool = false
    var statusMessage: String?
    var isError: Bool = false

    var biometricAvailable: Bool = false
    var biometricType: BiometricType = .none
    var biometricStatusMessage: String = ""

    private let biometricService: BiometricAuthenticating
    private let storageService: StorageService

    init(
        biometricService: BiometricAuthenticating = BiometricService(),
        storageService: StorageService = .shared
    ) {
        self.biometricService = biometricService
        self.storageService = storageService
        refreshBiometricAvailability()
    }

    func refreshBiometricAvailability() {
        let result = biometricService.checkAvailability()
        biometricAvailable = result.isAvailable
        biometricType = result.type
        biometricStatusMessage = result.statusMessage
    }

    func fillDemoCredentials() {
        email = AppConstants.DemoAccount.defaultEmail
        password = AppConstants.DemoAccount.defaultPassword
        clearMessage()
    }

    func clearMessage() {
        statusMessage = nil
        isError = false
    }

    func signInWithPassword(appState: AppState) {
        clearMessage()
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty else {
            showError("Please enter your email address.")
            return
        }
        guard isValidEmail(trimmedEmail) else {
            showError("Please enter a valid email address (e.g., name@domain.com).")
            return
        }
        guard !password.isEmpty else {
            showError("Please enter your password.")
            return
        }
        guard password.count >= AppConstants.Validation.minimumPasswordLength else {
            showError("Password must be at least \(AppConstants.Validation.minimumPasswordLength) characters.")
            return
        }
        guard storageService.validateCredentials(email: trimmedEmail, password: password) else {
            showError("Invalid email or password. Use the demo credentials or your saved profile email.")
            return
        }

        statusMessage = "Signed in successfully. Loading your gear..."
        isError = false
        appState.currentUser = storageService.loadUser()
        appState.isAuthenticated = true
    }

    @MainActor
    func signInWithBiometrics(appState: AppState) async {
        clearMessage()
        refreshBiometricAvailability()

        guard storageService.isBiometricEnabled() else {
            showError("Biometric login is currently disabled in Profile settings. Please sign in manually.")
            return
        }

        guard biometricAvailable else {
            showError(biometricStatusMessage)
            return
        }

        isAuthenticating = true
        defer { isAuthenticating = false }

        do {
            let reason = "Unlock GearTrack to manage your sports equipment and lockers."
            let authenticated = try await biometricService.authenticate(reason: reason)
            if authenticated {
                statusMessage = "\(biometricType.displayName) verified successfully."
                isError = false
                appState.currentUser = storageService.loadUser()
                appState.isAuthenticated = true
            } else {
                showError("Biometric verification was not completed.")
            }
        } catch let bioError as BiometricError {
            showError(bioError.localizedDescription)
        } catch {
            showError("Biometric authentication failed: \(error.localizedDescription)")
        }
    }

    func toggleBiometricSetting(_ enabled: Bool, appState: AppState) {
        storageService.setBiometricEnabled(enabled)
        appState.currentUser = storageService.loadUser()
    }

    func updateUserProfile(fullName: String, email: String, roleTitle: String, appState: AppState) -> String? {
        let cleanName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return "Full name cannot be empty." }
        guard isValidEmail(cleanEmail) else { return "Please enter a valid email address." }

        var user = storageService.loadUser()
        user.fullName = cleanName
        user.email = cleanEmail
        user.roleTitle = roleTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? AppConstants.DemoAccount.defaultRole
            : roleTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        storageService.saveUser(user)
        appState.currentUser = user
        return nil
    }

    func logout(appState: AppState) {
        password = ""
        statusMessage = "You have been signed out."
        isError = false
        appState.selectedTab = .home
        appState.isAuthenticated = false
    }

    private func showError(_ message: String) {
        statusMessage = message
        isError = true
    }

    private func isValidEmail(_ value: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
    }
}
