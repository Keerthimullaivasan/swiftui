import SwiftUI

/// Horizontal showcase of recently added sports gear items on the Dashboard.
struct RecentGearView: View {
    let recentItems: [SportsGear]
    let onViewAll: () -> Void
    let onAddFirstGear: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recently Added Gear")
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                if !recentItems.isEmpty {
                    Button("View All", action: onViewAll)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.electricBlue)
                }
            }

            if recentItems.isEmpty {
                EmptyStateView(
                    icon: "sportscourt",
                    title: "No Equipment Added Yet",
                    message: "Add your first sports gear item to track lockers and condition status.",
                    actionTitle: "Add New Gear",
                    action: onAddFirstGear
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(recentItems) { gear in
                            NavigationLink(destination: GearDetailView(gear: gear)) {
                                GearCard(gear: gear, width: 236)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}
