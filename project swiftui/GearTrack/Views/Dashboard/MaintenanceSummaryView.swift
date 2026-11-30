import SwiftUI

/// Displays equipment flagged as Needs Repair on the Dashboard.
struct MaintenanceSummaryView: View {
    let maintenanceItems: [SportsGear]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Maintenance Required")
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                if !maintenanceItems.isEmpty {
                    Text("\(maintenanceItems.count) item\(maintenanceItems.count == 1 ? "" : "s")")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppColors.statusRepair)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppColors.statusRepairBackground)
                        .clipShape(Capsule())
                }
            }

            if maintenanceItems.isEmpty {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(AppColors.statusReadyBackground)
                            .frame(width: 42, height: 42)
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(AppColors.statusReady)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("All Gear Match-Ready")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("No equipment currently requires repair or servicing.")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
                .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
            } else {
                VStack(spacing: 10) {
                    ForEach(maintenanceItems) { item in
                        NavigationLink(destination: GearDetailView(gear: item)) {
                            HStack(spacing: 12) {
                                GearThumbnailView(category: item.category, imageData: item.imageData, size: 48, cornerRadius: 10)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(AppColors.textPrimary)
                                        .lineLimit(1)

                                    Text(item.maintenanceNotes.isEmpty ? item.fullLockerLabel : item.maintenanceNotes)
                                        .font(.caption)
                                        .foregroundStyle(AppColors.textSecondary)
                                        .lineLimit(2)
                                }

                                Spacer()

                                ConditionBadge(condition: item.condition, compact: true)
                            }
                            .padding(12)
                            .background(AppColors.cardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
                            .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
