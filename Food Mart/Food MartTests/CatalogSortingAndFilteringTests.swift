//
//  CatalogSortingAndFilteringTests.swift
//  Food MartTests
//

import Foundation
import Testing
@testable import Food_Mart

@MainActor
struct CatalogSortingAndFilteringTests {
    @Test("The catalog initially sorts items by ascending price")
    func initialSortIsAscendingByPrice() async {
        let sut = makeCatalogModel()

        await sut.load()

        #expect(sut.sortOrder == .ascending)
        #expect(visibleItemIDs(in: sut) == [itemID(1), itemID(2), itemID(3), itemID(4), itemID(5)])
    }

    @Test("The catalog can sort items by descending price")
    func descendingPriceSort() async {
        let sut = makeCatalogModel()
        await sut.load()

        sut.setSortOrder(.descending)

        #expect(sut.sortOrder == .descending)
        #expect(visibleItemIDs(in: sut) == [itemID(4), itemID(5), itemID(3), itemID(2), itemID(1)])
    }

    @Test("Equal prices are deterministically ordered by stable item identifier")
    func equalPricesUseIDAsTieBreaker() async {
        let categoryID = categoryID(1)
        let catalog = Catalog(
            items: [
                foodItem(id: itemID(3), name: "Apples", price: 2, categoryID: categoryID),
                foodItem(id: itemID(1), name: "Ziti", price: 2, categoryID: categoryID),
                foodItem(id: itemID(2), name: "Oranges", price: 2, categoryID: categoryID),
            ],
            categories: [FoodCategory(id: categoryID, name: "Produce")]
        )
        let sut = CatalogModel(client: CatalogClient { catalog })

        await sut.load()

        #expect(visibleItemIDs(in: sut) == [itemID(1), itemID(2), itemID(3)])
    }

    @Test("Multiple category filters include items matching any selected category")
    func multipleCategoryFiltersUseORSemantics() async {
        let sut = makeCatalogModel()
        await sut.load()

        sut.setCategory(categoryID(1), selected: true)
        sut.setCategory(categoryID(3), selected: true)

        #expect(visibleItemIDs(in: sut) == [itemID(2), itemID(3), itemID(5)])
    }

    @Test("No selected categories show all items, and clearing filters restores all items")
    func clearingCategoryFiltersShowsAllItems() async {
        let sut = makeCatalogModel()
        await sut.load()
        let allItemIDs = visibleItemIDs(in: sut)

        sut.setCategory(categoryID(1), selected: true)
        #expect(visibleItemIDs(in: sut) == [itemID(2), itemID(3)])

        sut.clearCategoryFilters()

        #expect(sut.selectedCategoryIDs.isEmpty)
        #expect(visibleItemIDs(in: sut) == allItemIDs)
    }

    @Test("Sorting and filtering remain applied together")
    func sortingAndFilteringRemainAppliedTogether() async {
        let sut = makeCatalogModel()
        await sut.load()

        sut.setCategory(categoryID(1), selected: true)
        sut.setSortOrder(.descending)
        #expect(visibleItemIDs(in: sut) == [itemID(3), itemID(2)])

        sut.setCategory(categoryID(2), selected: true)

        #expect(visibleItemIDs(in: sut) == [itemID(4), itemID(3), itemID(2)])
    }

    @Test("A filter with no matches stays loaded, and clearing it restores all items")
    func noMatchesAndClearFilters() async {
        let sut = makeCatalogModel()
        await sut.load()

        sut.setCategory(categoryID(99), selected: true)

        #expect(sut.selectedCategoryIDs == [categoryID(99)])
        #expect(sut.hasActiveCategoryFilters)
        #expect(visibleItemIDs(in: sut).isEmpty)

        sut.clearCategoryFilters()

        #expect(sut.hasActiveCategoryFilters == false)
        #expect(visibleItemIDs(in: sut) == [itemID(1), itemID(2), itemID(3), itemID(4), itemID(5)])
    }
}

@MainActor
private func makeCatalogModel() -> CatalogModel {
    let catalog = Catalog(
        items: [
            foodItem(id: itemID(4), name: "Bread", price: 4, categoryID: categoryID(2)),
            foodItem(id: itemID(2), name: "Apples", price: 2, categoryID: categoryID(1)),
            foodItem(id: itemID(5), name: "Milk", price: 4, categoryID: categoryID(3)),
            foodItem(id: itemID(1), name: "Rice", price: 1, categoryID: categoryID(4)),
            foodItem(id: itemID(3), name: "Pears", price: 3, categoryID: categoryID(1)),
        ],
        categories: [
            FoodCategory(id: categoryID(1), name: "Produce"),
            FoodCategory(id: categoryID(2), name: "Bakery"),
            FoodCategory(id: categoryID(3), name: "Dairy"),
            FoodCategory(id: categoryID(4), name: "Pantry"),
            FoodCategory(id: categoryID(99), name: "Frozen"),
        ]
    )

    return CatalogModel(client: CatalogClient { catalog })
}

@MainActor
private func visibleItemIDs(in model: CatalogModel) -> [UUID] {
    guard case .loaded(let items) = model.state else {
        Issue.record("Expected the catalog to remain loaded, received \(model.state).")
        return []
    }

    return items.map(\.id)
}

private func foodItem(
    id: UUID,
    name: String,
    price: Decimal,
    categoryID: UUID
) -> FoodItem {
    FoodItem(
        id: id,
        name: name,
        price: price,
        categoryID: categoryID,
        imageURL: URL(fileURLWithPath: "/images/\(id.uuidString).png")
    )
}

private func itemID(_ finalByte: UInt8) -> UUID {
    UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, finalByte))
}

private func categoryID(_ finalByte: UInt8) -> UUID {
    UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, finalByte))
}
