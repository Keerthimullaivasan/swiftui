import SwiftUI

/// Dedicated Face ID / Touch ID authentication panel powered by Apple LocalAuthentication.
struct BiometricLoginView: View {
    let biometricAvailable: Bool
    let biometricType: BiometricType
    let statusMessage: String
    let isAuthenticating: Bool
    let onAuthenticate: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(biometricAvailable ? AppColors.electricBlueSoft : AppColors.elevatedSurface)
                        .frame(width: 48, height: 48)
                    Image(systemName: biometricType.sfSymbol)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(biometricAvailable ? AppColors.electricBlue : AppColors.textSecondary)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(biometricAvailable ? "Quick \(biometricType.displayName) Sign-In" : "Biometrics Unavailable")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textPrimary)

                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(AppColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }

            CustomButton(
                title: "Sign In with \(biometricType.displayName)",
                icon: biometricType.sfSymbol,
                style: .navy,
                isLoading: isAuthenticating,
                isDisabled: !biometricAvailable,
                action: onAuthenticate
            )
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}
