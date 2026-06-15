//
//  FoodItem.swift
//  Food Mart
//

import Foundation

nonisolated struct FoodItem: Decodable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let price: Decimal
    let categoryID: UUID
    let imageURL: URL

    private enum CodingKeys: String, CodingKey {
        case id = "uuid"
        case name
        case price
        case categoryID = "category_uuid"
        case imageURL = "image_url"
    }
}
