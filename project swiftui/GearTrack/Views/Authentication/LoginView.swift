import SwiftUI

/// Login screen with GearTrack branding, LocalAuthentication biometrics, and validated email/password fallback.
struct LoginView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = AuthenticationViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                heroHeader

                if let statusMessage = viewModel.statusMessage {
                    statusBanner(message: statusMessage, isError: viewModel.isError)
                }

                BiometricLoginView(
                    biometricAvailable: viewModel.biometricAvailable,
                    biometricType: viewModel.biometricType,
                    statusMessage: viewModel.biometricStatusMessage,
                    isAuthenticating: viewModel.isAuthenticating
                ) {
                    Task {
                        await viewModel.signInWithBiometrics(appState: appState)
                    }
                }

                manualLoginCard
            }
            .padding(.horizontal, AppConstants.Layout.screenPadding)
            .padding(.vertical, 24)
        }
        .background(AppColors.background.ignoresSafeArea())
        .onAppear {
            viewModel.refreshBiometricAvailability()
        }
    }

    private var heroHeader: some View {
        VStack(spacing: 14) {
            Image("GearLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 78, height: 78)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: AppColors.primaryNavy.opacity(0.25), radius: 10, x: 0, y: 5)

            VStack(spacing: 6) {
                Text(AppConstants.appName)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Welcome back! Securely manage your sports equipment and locker inventory.")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.84))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 18)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.18), radius: 14, x: 0, y: 6)
    }

    private var manualLoginCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Manual Sign-In")
                        .font(.headline)
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Use your GearTrack email and password")
                        .font(.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Button("Use Demo") {
                    viewModel.fillDemoCredentials()
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColors.electricBlue)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(AppColors.electricBlueSoft)
                .clipShape(Capsule())
            }

            CustomTextField(
                title: "Email Address",
                placeholder: AppConstants.DemoAccount.defaultEmail,
                icon: "envelope.fill",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                autocapitalization: .never
            )

            CustomTextField(
                title: "Password",
                placeholder: "Minimum 6 characters",
                icon: "lock.fill",
                text: $viewModel.password,
                isSecure: true
            )

            CustomButton(
                title: "Sign In",
                icon: "arrow.right.circle.fill",
                style: .primary
            ) {
                viewModel.signInWithPassword(appState: appState)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Demo Credentials")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(AppColors.textSecondary)
                Text("Email: \(AppConstants.DemoAccount.defaultEmail)  •  Password: \(AppConstants.DemoAccount.defaultPassword)")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.elevatedSurface)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private func statusBanner(message: String, isError: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? AppColors.statusRepair : AppColors.statusReady)
            Text(message)
                .font(.caption.weight(.medium))
                .foregroundStyle(isError ? AppColors.statusRepair : AppColors.statusReady)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(isError ? AppColors.statusRepairBackground : AppColors.statusReadyBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
