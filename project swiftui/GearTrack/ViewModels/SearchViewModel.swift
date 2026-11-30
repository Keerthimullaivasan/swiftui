import Foundation
import Observation

/// Manages dynamic search query, sport category filtering, and condition filtering.
@Observable
final class SearchViewModel {
    var searchText: String = ""
    var selectedCategory: SportCategory?
    var selectedCondition: GearCondition?

    var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || selectedCategory != nil
            || selectedCondition != nil
    }

    func clearFilters() {
        searchText = ""
        selectedCategory = nil
        selectedCondition = nil
    }

    func filteredGear(from items: [SportsGear], sortBy option: GearSortOption) -> [SportsGear] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filtered = items.filter { gear in
            let matchesQuery: Bool
            if query.isEmpty {
                matchesQuery = true
            } else {
                matchesQuery = gear.name.lowercased().contains(query)
                    || gear.brand.lowercased().contains(query)
                    || gear.storageLocation.lowercased().contains(query)
                    || gear.lockerNumber.lowercased().contains(query)
            }

            let matchesCategory = selectedCategory == nil || gear.category == selectedCategory
            let matchesCondition = selectedCondition == nil || gear.condition == selectedCondition
            return matchesQuery && matchesCategory && matchesCondition
        }

        switch option {
        case .recentlyAdded:
            return filtered.sorted { $0.createdAt > $1.createdAt }
        case .nameAscending:
            return filtered.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .purchaseDate:
            return filtered.sorted { $0.purchaseDate > $1.purchaseDate }
        }
    }
}
