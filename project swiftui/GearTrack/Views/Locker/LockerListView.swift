import SwiftData
import SwiftUI

/// Displays all storage lockers, item counts, capacity progress, and locker creation.
struct LockerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LockerLocation.lockerNumber) private var lockers: [LockerLocation]

    @State private var viewModel = LockerViewModel()
    @State private var showAddLockerSheet = false

    @State private var newName = ""
    @State private var newNumber = ""
    @State private var newZone = ""
    @State private var newCapacity = 10
    @State private var newNotes = ""

    var body: some View {
        let sortedLockers = viewModel.sortedLockers(lockers)

        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    summaryBanner(lockers: sortedLockers)

                    if sortedLockers.isEmpty {
                        EmptyStateView(
                            icon: "archivebox",
                            title: "No Storage Lockers",
                            message: "Create a locker location to organize where sports equipment is stored.",
                            actionTitle: "Add Locker",
                            action: { showAddLockerSheet = true }
                        )
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(sortedLockers) { locker in
                                NavigationLink(destination: LockerDetailView(locker: locker)) {
                                    lockerCard(locker)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, AppConstants.Layout.screenPadding)
                .padding(.top, 10)
                .padding(.bottom, AppConstants.Layout.bottomBarHeight + 20)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Lockers")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddLockerSheet = true
                    } label: {
                        Label("Add Locker", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.electricBlue)
                    }
                }
            }
            .sheet(isPresented: $showAddLockerSheet) {
                addLockerSheet
            }
            .alert("Locker Error", isPresented: $viewModel.showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unable to update locker.")
            }
        }
    }

    private func summaryBanner(lockers: [LockerLocation]) -> some View {
        let totalStored = lockers.reduce(0) { $0 + $1.itemCount }
        let emptyCount = lockers.filter { $0.itemCount == 0 }.count

        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(lockers.count) Active Lockers")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text("\(totalStored) equipment items assigned • \(emptyCount) empty")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.8))
            }
            Spacer()
            Image(systemName: "archivebox.fill")
                .font(.title2)
                .foregroundStyle(AppColors.limeGreen)
        }
        .padding(16)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
    }

    private func lockerCard(_ locker: LockerLocation) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(locker.itemCount == 0 ? AppColors.elevatedSurface : AppColors.electricBlueSoft)
                        .frame(width: 48, height: 48)
                    Image(systemName: "archivebox.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(locker.itemCount == 0 ? AppColors.textSecondary : AppColors.electricBlue)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(locker.name)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Locker #\(locker.lockerNumber) • \(locker.buildingZone)")
                        .font(.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }

                Spacer()

                Text(locker.itemCount == 0 ? "Empty" : "\(locker.itemCount) item\(locker.itemCount == 1 ? "" : "s")")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(locker.itemCount == 0 ? AppColors.textSecondary : AppColors.primaryNavy)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(locker.itemCount == 0 ? AppColors.elevatedSurface : AppColors.limeGreenSoft)
                    .clipShape(Capsule())
            }

            ProgressView(value: locker.utilizationRatio)
                .tint(locker.utilizationRatio > 0.85 ? AppColors.statusLoaned : AppColors.electricBlue)

            HStack {
                Text("Capacity: \(locker.itemCount)/\(locker.capacity)")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
                Spacer()
                Label("Manage", systemImage: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppColors.electricBlue)
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var addLockerSheet: some View {
        NavigationStack {
            Form {
                Section("Locker Identity") {
                    TextField("Locker Name (e.g., Turf Pavilion) *", text: $newName)
                    TextField("Locker Number (e.g., E-105) *", text: $newNumber)
                    TextField("Building / Wing", text: $newZone)
                }
                Section("Capacity & Notes") {
                    Stepper("Capacity: \(newCapacity) items", value: $newCapacity, in: 1...50)
                    TextField("Notes", text: $newNotes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("New Locker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddLockerSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        let created = viewModel.createLocker(
                            name: newName,
                            lockerNumber: newNumber,
                            buildingZone: newZone,
                            capacity: newCapacity,
                            notes: newNotes,
                            in: modelContext
                        )
                        if created {
                            newName = ""
                            newNumber = ""
                            newZone = ""
                            newCapacity = 10
                            newNotes = ""
                            showAddLockerSheet = false
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
