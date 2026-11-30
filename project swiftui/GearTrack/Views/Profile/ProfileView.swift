import SwiftData
import SwiftUI

/// User profile, biometric security settings, app info, and session logout screen.
struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @Query private var allGear: [SportsGear]
    @Query private var allLockers: [LockerLocation]

    @State private var authViewModel = AuthenticationViewModel()
    @State private var biometricEnabled: Bool = StorageService.shared.isBiometricEnabled()
    @State private var showEditProfileSheet = false
    @State private var showLogoutConfirmation = false

    @State private var editName = ""
    @State private var editEmail = ""
    @State private var editRole = ""
    @State private var profileError: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    profileHeaderCard

                    inventorySnapshotCard

                    securitySettingsCard

                    appInfoCard

                    CustomButton(title: "Log Out", icon: "rectangle.portrait.and.arrow.right", style: .destructive) {
                        showLogoutConfirmation = true
                    }
                }
                .padding(.horizontal, AppConstants.Layout.screenPadding)
                .padding(.top, 12)
                .padding(.bottom, AppConstants.Layout.bottomBarHeight + 24)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                authViewModel.refreshBiometricAvailability()
                biometricEnabled = appState.currentUser.biometricEnabled
            }
            .sheet(isPresented: $showEditProfileSheet) {
                editProfileSheet
            }
            .alert("Log Out of GearTrack?", isPresented: $showLogoutConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Log Out", role: .destructive) {
                    authViewModel.logout(appState: appState)
                }
            } message: {
                Text("You can sign back in anytime using \(authViewModel.biometricType.displayName) or your password.")
            }
        }
    }

    private var profileHeaderCard: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppColors.electricGradient)
                    .frame(width: 84, height: 84)
                Text(appState.currentUser.initials)
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
            .overlay(
                Circle()
                    .stroke(AppColors.limeGreen, lineWidth: 3)
            )

            VStack(spacing: 4) {
                Text(appState.currentUser.fullName)
                    .font(.title3.bold())
                    .foregroundStyle(AppColors.textPrimary)

                Text(appState.currentUser.email)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)

                Text(appState.currentUser.roleTitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.electricBlue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppColors.electricBlueSoft)
                    .clipShape(Capsule())
                    .padding(.top, 2)
            }

            Button {
                editName = appState.currentUser.fullName
                editEmail = appState.currentUser.email
                editRole = appState.currentUser.roleTitle
                profileError = nil
                showEditProfileSheet = true
            } label: {
                Label("Edit Profile", systemImage: "pencil")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.primaryNavy)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(AppColors.elevatedSurface)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private var inventorySnapshotCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("\(allGear.count)")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.primaryNavy)
                Text("Gear Items")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 36)

            VStack(spacing: 4) {
                Text("\(allLockers.count)")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.electricBlue)
                Text("Lockers")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(height: 36)

            VStack(spacing: 4) {
                Text("\(allGear.filter { $0.condition == .ready }.count)")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.statusReady)
                Text("Ready")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var securitySettingsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Biometric Security")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            Toggle(isOn: $biometricEnabled) {
                HStack(spacing: 12) {
                    Image(systemName: authViewModel.biometricType.sfSymbol)
                        .font(.title3)
                        .foregroundStyle(AppColors.electricBlue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Enable \(authViewModel.biometricType.displayName) Login")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text(authViewModel.biometricStatusMessage)
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
            }
            .tint(AppColors.electricBlue)
            .onChange(of: biometricEnabled) { _, newValue in
                authViewModel.toggleBiometricSetting(newValue, appState: appState)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var appInfoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Application")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            HStack {
                Label(AppConstants.appName, systemImage: "sportscourt.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                Text("v\(AppConstants.appVersion)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppColors.textSecondary)
            }

            Text(AppConstants.appSubtitle)
                .font(.caption)
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var editProfileSheet: some View {
        NavigationStack {
            Form {
                if let profileError {
                    Text(profileError)
                        .font(.caption)
                        .foregroundStyle(AppColors.statusRepair)
                }
                Section("Profile Information") {
                    TextField("Full Name *", text: $editName)
                    TextField("Email Address *", text: $editEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Role / Title", text: $editRole)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showEditProfileSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let error = authViewModel.updateUserProfile(
                            fullName: editName,
                            email: editEmail,
                            roleTitle: editRole,
                            appState: appState
                        )
                        if let error {
                            profileError = error
                        } else {
                            showEditProfileSheet = false
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
