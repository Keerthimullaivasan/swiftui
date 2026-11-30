import SwiftUI

/// Metric summary card rendered in the Dashboard 2x2 grid.
struct GearStatisticsCard: View {
    let title: String
    let value: Int
    let icon: String
    let accentColor: Color
    let iconBackground: Color
    var action: (() -> Void)? = nil

    var body: some View {
        Button {
            action?()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(iconBackground)
                            .frame(width: 38, height: 38)
                        Image(systemName: icon)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(accentColor)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary.opacity(0.6))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(value)")
                        .font(.title.bold())
                        .foregroundStyle(AppColors.textPrimary)
                        .contentTransition(.numericText())

                    Text(title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.cardCornerRadius, style: .continuous))
            .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}
