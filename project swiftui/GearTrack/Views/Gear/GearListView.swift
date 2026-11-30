import SwiftData
import SwiftUI

/// Searchable, filterable, and sortable catalog of all registered sports equipment.
struct GearListView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SportsGear.createdAt, order: .reverse) private var allGear: [SportsGear]

    @State private var gearViewModel = GearViewModel()
    @State private var searchViewModel = SearchViewModel()
    @State private var showAddGearSheet = false
    @State private var isGridLayout = false

    var body: some View {
        let filteredGear = searchViewModel.filteredGear(from: allGear, sortBy: gearViewModel.sortOption)

        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    SearchFilterView(viewModel: searchViewModel)

                    controlsBar(resultCount: filteredGear.count)

                    if filteredGear.isEmpty {
                        emptyContent
                    } else if isGridLayout {
                        gridLayout(items: filteredGear)
                    } else {
                        listLayout(items: filteredGear)
                    }
                }
                .padding(.horizontal, AppConstants.Layout.screenPadding)
                .padding(.top, 10)
                .padding(.bottom, AppConstants.Layout.bottomBarHeight + 20)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle("Sports Gear")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddGearSheet = true
                    } label: {
                        Label("Add Gear", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.electricBlue)
                    }
                }
            }
            .sheet(isPresented: $showAddGearSheet) {
                AddGearView()
            }
            .alert(
                "Delete Equipment?",
                isPresented: $gearViewModel.showDeleteConfirmation,
                presenting: gearViewModel.gearPendingDeletion
            ) { _ in
                Button("Cancel", role: .cancel) {
                    gearViewModel.gearPendingDeletion = nil
                }
                Button("Delete", role: .destructive) {
                    gearViewModel.confirmDelete(in: modelContext)
                }
            } message: { gear in
                Text("Are you sure you want to permanently remove \"\(gear.name)\" from storage?")
            }
            .alert("Action Error", isPresented: $gearViewModel.showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(gearViewModel.errorMessage ?? "An unexpected error occurred.")
            }
            .onAppear {
                applyPendingFiltersIfNeeded()
            }
            .onChange(of: appState.pendingConditionFilter) { _, _ in
                applyPendingFiltersIfNeeded()
            }
            .onChange(of: appState.pendingCategoryFilter) { _, _ in
                applyPendingFiltersIfNeeded()
            }
        }
    }

    private func controlsBar(resultCount: Int) -> some View {
        HStack {
            Text("\(resultCount) item\(resultCount == 1 ? "" : "s")")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColors.textSecondary)

            Spacer()

            Menu {
                Picker("Sort By", selection: $gearViewModel.sortOption) {
                    ForEach(GearSortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text(gearViewModel.sortOption.rawValue)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppColors.primaryNavy)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(AppColors.cardBackground)
                .clipShape(Capsule())
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isGridLayout.toggle()
                }
            } label: {
                Image(systemName: isGridLayout ? "list.bullet" : "square.grid.2x2")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppColors.primaryNavy)
                    .padding(8)
                    .background(AppColors.cardBackground)
                    .clipShape(Circle())
            }
            .accessibilityLabel(isGridLayout ? "Switch to list view" : "Switch to grid view")
        }
    }

    private func listLayout(items: [SportsGear]) -> some View {
        LazyVStack(spacing: 12) {
            ForEach(items) { gear in
                NavigationLink(destination: GearDetailView(gear: gear)) {
                    GearRowView(gear: gear)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        gearViewModel.requestDelete(gear)
                    } label: {
                        Label("Delete Gear", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func gridLayout(items: [SportsGear]) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items) { gear in
                NavigationLink(destination: GearDetailView(gear: gear)) {
                    GearCard(gear: gear)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        gearViewModel.requestDelete(gear)
                    } label: {
                        Label("Delete Gear", systemImage: "trash")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var emptyContent: some View {
        if searchViewModel.hasActiveFilters {
            EmptyStateView(
                icon: "magnifyingglass",
                title: "No Matching Gear",
                message: "Try adjusting your search keywords or clearing active filters.",
                actionTitle: "Clear Filters",
                action: { searchViewModel.clearFilters() }
            )
        } else {
            EmptyStateView(
                icon: "sportscourt",
                title: "No Equipment Registered",
                message: "Tap Add New Gear to log your cricket, football, tennis, cycling, or gym gear.",
                actionTitle: "Add New Gear",
                action: { showAddGearSheet = true }
            )
        }
    }

    private func applyPendingFiltersIfNeeded() {
        if let pendingCondition = appState.pendingConditionFilter {
            searchViewModel.selectedCondition = pendingCondition
            appState.pendingConditionFilter = nil
        }
        if let pendingCategory = appState.pendingCategoryFilter {
            searchViewModel.selectedCategory = pendingCategory
            appState.pendingCategoryFilter = nil
        }
    }
}
