//
//  CatalogModel.swift
//  Food Mart
//

import Foundation
import Observation

@MainActor
@Observable
final class CatalogModel {
    private let client: CatalogClient
    private var catalog: Catalog?

    private(set) var state: CatalogState = .idle
    private(set) var sortOrder: PriceSortOrder = .ascending
    private(set) var selectedCategoryIDs: Set<UUID> = []
    private(set) var categories: [FoodCategory] = []

    var hasActiveCategoryFilters: Bool {
        selectedCategoryIDs.isEmpty == false
    }

    init(client: CatalogClient = .live) {
        self.client = client
    }

    func load() async {
        if case .loading = state {
            return
        }

        let previousState = state
        state = .loading

        do {
            let catalog = try await client.load()
            try Task.checkCancellation()
            self.catalog = catalog
            categories = catalog.categories
            presentCatalog()
        } catch where Task.isCancelled {
            state = previousState
        } catch {
            state = .failed
        }
    }

    func setSortOrder(_ sortOrder: PriceSortOrder) {
        guard self.sortOrder != sortOrder else {
            return
        }

        self.sortOrder = sortOrder
        updatePresentedCatalog()
    }

    func setCategory(_ categoryID: UUID, selected: Bool) {
        let selectionChanged: Bool

        if selected {
            selectionChanged = selectedCategoryIDs.insert(categoryID).inserted
        } else {
            selectionChanged = selectedCategoryIDs.remove(categoryID) != nil
        }

        guard selectionChanged else {
            return
        }

        updatePresentedCatalog()
    }

    func clearCategoryFilters() {
        guard hasActiveCategoryFilters else {
            return
        }

        selectedCategoryIDs.removeAll()
        updatePresentedCatalog()
    }

    private func updatePresentedCatalog() {
        guard case .loaded = state else {
            return
        }

        presentCatalog()
    }

    private func presentCatalog() {
        guard let catalog else {
            return
        }

        guard catalog.items.isEmpty == false else {
            state = .empty
            return
        }

        let filteredItems = catalog.items.filter { item in
            selectedCategoryIDs.isEmpty || selectedCategoryIDs.contains(item.categoryID)
        }
        let sortedItems = filteredItems.sorted { lhs, rhs in
            if lhs.price == rhs.price {
                return lhs.id.uuidString < rhs.id.uuidString
            }

            switch sortOrder {
            case .ascending:
                return lhs.price < rhs.price
            case .descending:
                return lhs.price > rhs.price
            }
        }
        state = .loaded(catalog.presentedItems(for: sortedItems))
    }
}
