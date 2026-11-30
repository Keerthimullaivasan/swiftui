import SwiftData
import SwiftUI

/// Primary home dashboard displaying live statistics, quick actions, recent gear, and maintenance alerts.
struct DashboardView: View {
    @Environment(AppState.self) private var appState
    @Query(sort: \SportsGear.createdAt, order: .reverse) private var allGear: [SportsGear]

    @State private var viewModel = DashboardViewModel()
    @State private var showAddGearSheet = false
    @State private var showNotificationsSheet = false

    var body: some View {
        let stats = viewModel.stats(from: allGear)
        let recent = viewModel.recentGear(from: allGear)
        let maintenance = viewModel.maintenanceRequiredGear(from: allGear)
        let attentionCount = viewModel.attentionCount(from: allGear)

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerCard(attentionCount: attentionCount)

                    statsGrid(stats: stats)

                    quickActionsSection

                    RecentGearView(
                        recentItems: recent,
                        onViewAll: { appState.navigateToGear() },
                        onAddFirstGear: { showAddGearSheet = true }
                    )

                    MaintenanceSummaryView(maintenanceItems: maintenance)
                }
                .padding(.horizontal, AppConstants.Layout.screenPadding)
                .padding(.top, 12)
                .padding(.bottom, AppConstants.Layout.bottomBarHeight + 20)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddGearSheet) {
                AddGearView()
            }
            .sheet(isPresented: $showNotificationsSheet) {
                alertsSheet(
                    maintenance: maintenance,
                    loaned: viewModel.loanedOutGear(from: allGear)
                )
            }
        }
    }

    private func headerCard(attentionCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image("GearLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 42, height: 42)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(AppConstants.appName)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text(Date().formattedHeaderDate)
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.75))
                }

                Spacer()

                Button {
                    showNotificationsSheet = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(Color.white.opacity(0.14))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "bell.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.white)
                            )

                        if attentionCount > 0 {
                            Text("\(attentionCount)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(AppColors.primaryNavy)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(AppColors.limeGreen)
                                .clipShape(Capsule())
                                .offset(x: 4, y: -3)
                        }
                    }
                }
                .accessibilityLabel("Equipment alerts")

                Button {
                    appState.selectedTab = .profile
                } label: {
                    Circle()
                        .fill(AppColors.electricBlue)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Text(appState.currentUser.initials)
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                        )
                }
                .accessibilityLabel("Open Profile")
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back, \(appState.currentUser.firstName)")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text("Track readiness, locker assignments, and repair logs at a glance.")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.8))
            }
        }
        .padding(18)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.18), radius: 12, x: 0, y: 5)
    }

    private func statsGrid(stats: DashboardStats) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

        return LazyVGrid(columns: columns, spacing: 12) {
            GearStatisticsCard(
                title: "Total Gear Items",
                value: stats.totalGear,
                icon: "sportscourt.fill",
                accentColor: AppColors.electricBlue,
                iconBackground: AppColors.electricBlueSoft
            ) {
                appState.navigateToGear()
            }

            GearStatisticsCard(
                title: "Ready to Use",
                value: stats.readyCount,
                icon: "checkmark.circle.fill",
                accentColor: AppColors.statusReady,
                iconBackground: AppColors.statusReadyBackground
            ) {
                appState.navigateToGear(condition: .ready)
            }

            GearStatisticsCard(
                title: "Needs Maintenance",
                value: stats.needsMaintenanceCount,
                icon: "wrench.and.screwdriver.fill",
                accentColor: AppColors.statusRepair,
                iconBackground: AppColors.statusRepairBackground
            ) {
                appState.navigateToGear(condition: .needsRepair)
            }

            GearStatisticsCard(
                title: "Loaned Out",
                value: stats.loanedOutCount,
                icon: "arrow.up.right.circle.fill",
                accentColor: AppColors.statusLoaned,
                iconBackground: AppColors.statusLoanedBackground
            ) {
                appState.navigateToGear(condition: .loanedOut)
            }
        }
    }

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            HStack(spacing: 10) {
                quickActionButton(
                    title: "Add New Gear",
                    icon: "plus.circle.fill",
                    tint: AppColors.limeGreen,
                    foreground: AppColors.primaryNavy
                ) {
                    showAddGearSheet = true
                }

                quickActionButton(
                    title: "View All Gear",
                    icon: "list.bullet.rectangle.fill",
                    tint: AppColors.electricBlue,
                    foreground: .white
                ) {
                    appState.navigateToGear()
                }

                quickActionButton(
                    title: "Manage Lockers",
                    icon: "archivebox.fill",
                    tint: AppColors.primaryNavy,
                    foreground: .white
                ) {
                    appState.selectedTab = .lockers
                }
            }
        }
    }

    private func quickActionButton(
        title: String,
        icon: String,
        tint: Color,
        foreground: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                Text(title)
                    .font(.caption.weight(.bold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: 74)
            .padding(.horizontal, 8)
            .background(tint)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: AppColors.primaryNavy.opacity(0.08), radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }

    private func alertsSheet(maintenance: [SportsGear], loaned: [SportsGear]) -> some View {
        NavigationStack {
            List {
                if maintenance.isEmpty && loaned.isEmpty {
                    Section {
                        EmptyStateView(
                            icon: "bell.slash",
                            title: "No Active Alerts",
                            message: "All equipment is ready and accounted for in lockers."
                        )
                        .listRowBackground(Color.clear)
                    }
                } else {
                    if !maintenance.isEmpty {
                        Section("Needs Maintenance (\(maintenance.count))") {
                            ForEach(maintenance) { gear in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(gear.name).font(.subheadline.weight(.semibold))
                                        Text(gear.maintenanceNotes.isEmpty ? gear.fullLockerLabel : gear.maintenanceNotes)
                                            .font(.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                    Spacer()
                                    ConditionBadge(condition: gear.condition, compact: true)
                                }
                            }
                        }
                    }

                    if !loaned.isEmpty {
                        Section("Currently Loaned Out (\(loaned.count))") {
                            ForEach(loaned) { gear in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(gear.name).font(.subheadline.weight(.semibold))
                                        Text(gear.fullLockerLabel)
                                            .font(.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                    Spacer()
                                    ConditionBadge(condition: gear.condition, compact: true)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Equipment Alerts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showNotificationsSheet = false }
                }
            }
        }
    }
}
