import SwiftData
import SwiftUI

/// Full equipment detail view supporting condition status updates, editing, and confirmed deletion.
struct GearDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let gear: SportsGear

    @State private var viewModel = GearViewModel()
    @State private var showEditSheet = false
    @State private var showConditionDialog = false
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                heroSection

                conditionOverviewCard

                specificationsCard

                maintenanceCard

                actionButtonsSection
            }
            .padding(.horizontal, AppConstants.Layout.screenPadding)
            .padding(.top, 12)
            .padding(.bottom, AppConstants.Layout.bottomBarHeight + 24)
        }
        .background(AppColors.background.ignoresSafeArea())
        .navigationTitle("Equipment Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditSheet) {
            EditGearView(gear: gear)
        }
        .confirmationDialog(
            "Update Condition Status",
            isPresented: $showConditionDialog,
            titleVisibility: .visible
        ) {
            ForEach(GearCondition.allCases) { condition in
                Button(condition.displayName) {
                    viewModel.updateCondition(for: gear, to: condition, in: modelContext)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose the current status for \(gear.name).")
        }
        .alert("Delete Equipment?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if viewModel.deleteGearDirectly(gear, in: modelContext) {
                    dismiss()
                }
            }
        } message: {
            Text("This will permanently remove \"\(gear.name)\" from your local inventory.")
        }
        .alert("Error", isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Unable to complete operation.")
        }
    }

    private var heroSection: some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                GearThumbnailView(category: gear.category, imageData: gear.imageData, size: 92, cornerRadius: 18)

                VStack(alignment: .leading, spacing: 6) {
                    ConditionBadge(condition: gear.condition)

                    Text(gear.name)
                        .font(.title3.bold())
                        .foregroundStyle(AppColors.textPrimary)

                    HStack(spacing: 6) {
                        Label(gear.category.displayName, systemImage: gear.category.sfSymbol)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColors.electricBlue)
                        if !gear.brand.isEmpty {
                            Text("• \(gear.brand)")
                                .font(.caption)
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    private var conditionOverviewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Condition Status")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            Text(gear.condition.descriptionText)
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)

            HStack(spacing: 8) {
                ForEach(GearCondition.allCases) { status in
                    let isCurrent = gear.condition == status
                    Button {
                        viewModel.updateCondition(for: gear, to: status, in: modelContext)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: status.sfSymbol)
                                .font(.caption2)
                            Text(status.displayName)
                                .font(.caption.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .foregroundStyle(isCurrent ? .white : status.badgeColor)
                        .background(isCurrent ? status.badgeColor : status.backgroundTint)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var specificationsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Storage & Specifications")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            detailRow(label: "Storage Location", value: gear.storageLocation, icon: "building.2.fill")
            Divider()
            detailRow(label: "Locker Number", value: gear.lockerNumber, icon: "archivebox.fill")
            Divider()
            detailRow(label: "Purchase Date", value: gear.purchaseDate.formattedMediumDate, icon: "calendar")
            Divider()
            detailRow(label: "Brand", value: gear.brand.isEmpty ? "Not specified" : gear.brand, icon: "tag.fill")
            Divider()
            detailRow(
                label: "Model / Specs",
                value: gear.specifications.isEmpty ? "No specifications recorded" : gear.specifications,
                icon: "info.circle.fill"
            )
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var maintenanceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Maintenance Notes", systemImage: "wrench.and.screwdriver.fill")
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                Text("Updated \(gear.updatedAt.relativeDescription)")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Text(gear.maintenanceNotes.isEmpty ? "No maintenance notes logged." : gear.maintenanceNotes)
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }

    private var actionButtonsSection: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                CustomButton(title: "Edit Gear", icon: "pencil", style: .primary) {
                    showEditSheet = true
                }

                CustomButton(title: "Update Condition", icon: "arrow.triangle.2.circlepath", style: .navy) {
                    showConditionDialog = true
                }
            }

            CustomButton(title: "Delete Gear", icon: "trash.fill", style: .destructive) {
                showDeleteAlert = true
            }
        }
    }

    private func detailRow(label: String, value: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(AppColors.electricBlue)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
                Text(value)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppColors.textPrimary)
            }
            Spacer(minLength: 0)
        }
    }
}
