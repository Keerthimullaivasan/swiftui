import SwiftUI

/// Reusable card presentation for recently added gear and grid layouts.
struct GearCard: View {
    let gear: SportsGear
    var width: CGFloat? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                GearThumbnailView(category: gear.category, imageData: gear.imageData, size: 54, cornerRadius: 12)

                Spacer(minLength: 4)

                ConditionBadge(condition: gear.condition, compact: true)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(gear.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Image(systemName: gear.category.sfSymbol)
                        .font(.caption2)
                        .foregroundStyle(AppColors.electricBlue)
                    Text(gear.category.displayName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppColors.textSecondary)
                    if !gear.brand.isEmpty {
                        Text("• \(gear.brand)")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }
                }
            }

            Divider()
                .background(AppColors.divider)

            HStack(spacing: 6) {
                Image(systemName: "archivebox.fill")
                    .font(.caption2)
                    .foregroundStyle(AppColors.limeGreenDark)
                Text(gear.fullLockerLabel)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)
            }
        }
        .padding(14)
        .frame(width: width, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
        .shadow(color: AppColors.primaryNavy.opacity(0.06), radius: AppConstants.Layout.cardShadowRadius, x: 0, y: AppConstants.Layout.cardShadowY)
    }
}
