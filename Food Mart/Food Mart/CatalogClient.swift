//
//  CatalogClient.swift
//  Food Mart
//

import Foundation

nonisolated struct CatalogClient: Sendable {
    var load: @Sendable () async throws -> Catalog
}

extension CatalogClient {
    nonisolated static let live = CatalogClient {
        async let items: [FoodItem] = fetch(CatalogEndpoint.items.url)
        async let categories: [FoodCategory] = fetch(CatalogEndpoint.categories.url)

        return try await Catalog(items: items, categories: categories)
    }

    nonisolated static let preview = CatalogClient {
        let categoryID = UUID(uuidString: "B1F6D8A5-0E29-4D70-8D4F-1F8C1D7A5B12")!

        return Catalog(
            items: [
                FoodItem(
                    id: UUID(uuidString: "A1F7B3E5-4C1D-42E9-8F2A-8CBB8B1F6F01")!,
                    name: "Bananas",
                    price: 1.49,
                    categoryID: categoryID,
                    imageURL: URL(string: "https://7shifts.github.io/mobile-takehome/images/bananas.png")!
                ),
            ],
            categories: [
                FoodCategory(id: categoryID, name: "Produce"),
            ]
        )
    }

    private static func fetch<Value: Decodable & Sendable>(_ url: URL) async throws -> Value {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let response = response as? HTTPURLResponse,
              200..<300 ~= response.statusCode else {
            throw CatalogClientError.unsuccessfulResponse
        }

        return try JSONDecoder().decode(Value.self, from: data)
    }
}

private nonisolated enum CatalogEndpoint {
    case items
    case categories

    var url: URL {
        switch self {
        case .items:
            URL(string: "https://7shifts.github.io/mobile-takehome/api/food_items.json")!
        case .categories:
            URL(string: "https://7shifts.github.io/mobile-takehome/api/food_item_categories.json")!
        }
    }
}

private nonisolated enum CatalogClientError: Error {
    case unsuccessfulResponse
}
