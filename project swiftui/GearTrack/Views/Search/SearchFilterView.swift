import SwiftUI

/// Search bar and dynamic category/condition filter strip.
struct SearchFilterView: View {
    @Bindable var viewModel: SearchViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColors.electricBlue)

                TextField("Search gear name or brand...", text: $viewModel.searchText)
                    .font(.subheadline)
                    .autocorrectionDisabled()

                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear search text")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: AppColors.primaryNavy.opacity(0.05), radius: 6, x: 0, y: 2)

            // Sport category chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(
                        title: "All Categories",
                        icon: "square.grid.2x2",
                        isSelected: viewModel.selectedCategory == nil,
                        selectedTint: AppColors.primaryNavy
                    ) {
                        viewModel.selectedCategory = nil
                    }

                    ForEach(SportCategory.allCases) { category in
                        filterChip(
                            title: category.displayName,
                            icon: category.sfSymbol,
                            isSelected: viewModel.selectedCategory == category,
                            selectedTint: AppColors.electricBlue
                        ) {
                            viewModel.selectedCategory = (viewModel.selectedCategory == category) ? nil : category
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            // Condition status chips + Clear Filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(GearCondition.allCases) { condition in
                        filterChip(
                            title: condition.displayName,
                            icon: condition.sfSymbol,
                            isSelected: viewModel.selectedCondition == condition,
                            selectedTint: condition.badgeColor
                        ) {
                            viewModel.selectedCondition = (viewModel.selectedCondition == condition) ? nil : condition
                        }
                    }

                    if viewModel.hasActiveFilters {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.clearFilters()
                            }
                        } label: {
                            Label("Clear Filters", systemImage: "xmark")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.statusRepair)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(AppColors.statusRepairBackground)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private func filterChip(
        title: String,
        icon: String,
        isSelected: Bool,
        selectedTint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption2.weight(.semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSelected ? .white : AppColors.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? selectedTint : AppColors.cardBackground)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.clear : AppColors.divider, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
