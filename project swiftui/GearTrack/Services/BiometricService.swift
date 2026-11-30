import Foundation
import LocalAuthentication

/// Supported device biometric authentication modalities.
enum BiometricType {
    case faceID
    case touchID
    case opticID
    case none

    var displayName: String {
        switch self {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        case .none: return "Biometrics"
        }
    }

    var sfSymbol: String {
        switch self {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .opticID: return "opticid"
        case .none: return "lock.shield"
        }
    }
}

/// Typed errors surfaced by Apple LocalAuthentication.
enum BiometricError: LocalizedError, Equatable {
    case notAvailable
    case notEnrolled
    case lockedOut
    case cancelled
    case authenticationFailed
    case passcodeNotSet
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "Biometric authentication is not available on this device. Please use your email and password."
        case .notEnrolled:
            return "No Face ID or Touch ID is enrolled on this device. Configure biometrics in iOS Settings or sign in manually."
        case .lockedOut:
            return "Biometric authentication is temporarily locked after too many failed attempts. Please sign in with your email and password."
        case .cancelled:
            return "Biometric authentication was cancelled."
        case .authenticationFailed:
            return "Biometric verification did not match. Please try again or use manual sign-in."
        case .passcodeNotSet:
            return "A device passcode must be set before using biometric authentication."
        case .unknown(let message):
            return message
        }
    }
}

protocol BiometricAuthenticating {
    func checkAvailability() -> (isAvailable: Bool, type: BiometricType, statusMessage: String)
    func authenticate(reason: String) async throws -> Bool
}

/// Handles real device Face ID / Touch ID authentication via Apple's LocalAuthentication framework.
final class BiometricService: BiometricAuthenticating {
    func checkAvailability() -> (isAvailable: Bool, type: BiometricType, statusMessage: String) {
        let context = LAContext()
        var authError: NSError?
        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authError)
        let type = mapBiometryType(context.biometryType)

        if canEvaluate {
            return (true, type, "\(type.displayName) is ready for quick sign-in.")
        }

        if let laError = authError as? LAError {
            let mapped = mapLAError(laError)
            return (false, type, mapped.localizedDescription)
        }

        return (false, type, BiometricError.notAvailable.localizedDescription)
    }

    func authenticate(reason: String) async throws -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Use Password"
        var policyError: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &policyError) else {
            if let laError = policyError as? LAError {
                throw mapLAError(laError)
            }
            throw BiometricError.notAvailable
        }

        do {
            return try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)
        } catch let laError as LAError {
            throw mapLAError(laError)
        } catch {
            throw BiometricError.unknown(error.localizedDescription)
        }
    }

    private func mapBiometryType(_ biometryType: LABiometryType) -> BiometricType {
        switch biometryType {
        case .faceID:
            return .faceID
        case .touchID:
            return .touchID
        case .opticID:
            return .opticID
        case .none:
            return .none
        @unknown default:
            return .none
        }
    }

    private func mapLAError(_ error: LAError) -> BiometricError {
        switch error.code {
        case .biometryNotAvailable:
            return .notAvailable
        case .biometryNotEnrolled:
            return .notEnrolled
        case .biometryLockout:
            return .lockedOut
        case .userCancel, .appCancel, .systemCancel, .userFallback:
            return .cancelled
        case .authenticationFailed:
            return .authenticationFailed
        case .passcodeNotSet:
            return .passcodeNotSet
        default:
            return .unknown(error.localizedDescription)
        }
    }
}
