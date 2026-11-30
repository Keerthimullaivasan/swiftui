import SwiftUI

/// Detailed list row for a single sports gear record.
struct GearRowView: View {
    let gear: SportsGear

    var body: some View {
        HStack(spacing: 14) {
            GearThumbnailView(category: gear.category, imageData: gear.imageData, size: 62, cornerRadius: 14)

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .top, spacing: 8) {
                    Text(gear.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    ConditionBadge(condition: gear.condition, compact: true)
                }

                HStack(spacing: 6) {
                    Label(gear.category.displayName, systemImage: gear.category.sfSymbol)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppColors.electricBlue)

                    if !gear.brand.isEmpty {
                        Text("• \(gear.brand)")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }
                }

                HStack(spacing: 10) {
                    Label(gear.fullLockerLabel, systemImage: "archivebox.fill")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)

                    Spacer()

                    Text(gear.purchaseDate.formattedMediumDate)
                        .font(.caption2)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
    }
}
