import SwiftData
import SwiftUI

/// Detailed locker view showing assigned equipment, empty state, location updates, and gear assignment.
struct LockerDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SportsGear.name) private var allGear: [SportsGear]

    let locker: LockerLocation

    @State private var viewModel = LockerViewModel()
    @State private var showEditLockerSheet = false
    @State private var showAssignGearSheet = false
    @State private var showDeleteAlert = false

    @State private var editName = ""
    @State private var editNumber = ""
    @State private var editZone = ""
    @State private var editCapacity = 10
    @State private var editNotes = ""

    var body: some View {
        let storedGear = allGear.filter { $0.locker?.id == locker.id }
        let assignableGear = allGear.filter { $0.locker?.id != locker.id }

        ScrollView {
            VStack(spacing: 18) {
                headerCard(itemCount: storedGear.count)

                actionBar(canAssignMore: !assignableGear.isEmpty)

                storedGearSection(storedGear: storedGear)
            }
            .padding(.horizontal, AppConstants.Layout.screenPadding)
            .padding(.top, 12)
            .padding(.bottom, AppConstants.Layout.bottomBarHeight + 24)
        }
        .background(AppColors.background.ignoresSafeArea())
        .navigationTitle("Locker #\(locker.lockerNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(AppColors.statusRepair)
                }
                .accessibilityLabel("Delete locker")
            }
        }
        .sheet(isPresented: $showEditLockerSheet) {
            editLockerSheet
        }
        .sheet(isPresented: $showAssignGearSheet) {
            assignGearSheet(assignableGear: assignableGear)
        }
        .alert("Delete Locker?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if viewModel.deleteLocker(locker, in: modelContext) {
                    dismiss()
                }
            }
        } message: {
            Text("Stored gear items will remain in your inventory as Unassigned.")
        }
        .alert("Locker Error", isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Unable to complete action.")
        }
    }

    private func headerCard(itemCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(locker.name)
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                    Text("Locker #\(locker.lockerNumber) • \(locker.buildingZone)")
                        .font(.caption)
                        .foregroundStyle(Color.white.opacity(0.8))
                }
                Spacer()
                Text("\(itemCount)/\(locker.capacity)")
                    .font(.headline.bold())
                    .foregroundStyle(AppColors.primaryNavy)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.limeGreen)
                    .clipShape(Capsule())
            }

            if !locker.notes.isEmpty {
                Text(locker.notes)
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.85))
            }
        }
        .padding(18)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
    }

    private func actionBar(canAssignMore: Bool) -> some View {
        HStack(spacing: 10) {
            CustomButton(title: "Assign Gear", icon: "plus.circle.fill", style: .primary, isDisabled: !canAssignMore) {
                showAssignGearSheet = true
            }

            CustomButton(title: "Update Location", icon: "pencil", style: .secondary) {
                editName = locker.name
                editNumber = locker.lockerNumber
                editZone = locker.buildingZone
                editCapacity = locker.capacity
                editNotes = locker.notes
                showEditLockerSheet = true
            }
        }
    }

    private func storedGearSection(storedGear: [SportsGear]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Stored Equipment (\(storedGear.count))")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            if storedGear.isEmpty {
                EmptyStateView(
                    icon: "archivebox",
                    title: "This Locker Is Empty",
                    message: "Assign existing sports equipment to keep track of items stored in Locker #\(locker.lockerNumber).",
                    actionTitle: allGear.isEmpty ? nil : "Assign Equipment",
                    action: allGear.isEmpty ? nil : { showAssignGearSheet = true }
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(storedGear) { gear in
                        NavigationLink(destination: GearDetailView(gear: gear)) {
                            GearRowView(gear: gear)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.unassignGear(gear, in: modelContext)
                            } label: {
                                Label("Remove from Locker", systemImage: "tray.and.arrow.up")
                            }
                        }
                    }
                }
            }
        }
    }

    private var editLockerSheet: some View {
        NavigationStack {
            Form {
                Section("Location Details") {
                    TextField("Locker Name *", text: $editName)
                    TextField("Locker Number *", text: $editNumber)
                    TextField("Building / Zone", text: $editZone)
                }
                Section("Capacity & Notes") {
                    Stepper("Capacity: \(editCapacity) items", value: $editCapacity, in: 1...50)
                    TextField("Notes", text: $editNotes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Update Locker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showEditLockerSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = viewModel.updateLocker(
                            locker,
                            name: editName,
                            lockerNumber: editNumber,
                            buildingZone: editZone,
                            capacity: editCapacity,
                            notes: editNotes,
                            in: modelContext
                        )
                        if updated {
                            showEditLockerSheet = false
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func assignGearSheet(assignableGear: [SportsGear]) -> some View {
        NavigationStack {
            List {
                if assignableGear.isEmpty {
                    Text("All registered equipment is already assigned to this locker.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    ForEach(assignableGear) { gear in
                        Button {
                            viewModel.assignGear(gear, to: locker, in: modelContext)
                            showAssignGearSheet = false
                        } label: {
                            HStack(spacing: 12) {
                                GearThumbnailView(category: gear.category, imageData: gear.imageData, size: 46, cornerRadius: 10)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(gear.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(AppColors.textPrimary)
                                    Text("Currently: \(gear.fullLockerLabel)")
                                        .font(.caption)
                                        .foregroundStyle(AppColors.textSecondary)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(AppColors.electricBlue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Assign to #\(locker.lockerNumber)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { showAssignGearSheet = false }
                }
            }
        }
    }
}
