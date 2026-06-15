//
//  Catalog.swift
//  Food Mart
//

nonisolated struct Catalog: Sendable {
    let items: [FoodItem]
    let categories: [FoodCategory]

    var presentedItems: [PresentedFoodItem] {
        presentedItems(for: items)
    }

    func presentedItems(for items: [FoodItem]) -> [PresentedFoodItem] {
        let categoryNames = Dictionary(
            uniqueKeysWithValues: categories.map { ($0.id, $0.name) }
        )

        return items.map { item in
            PresentedFoodItem(
                id: item.id,
                name: item.name,
                price: item.price,
                categoryName: categoryNames[item.categoryID] ?? "Unknown category",
                imageURL: item.imageURL
            )
        }
    }
}
