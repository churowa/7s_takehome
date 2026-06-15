//
//  FoodCategory.swift
//  Food Mart
//

import Foundation

nonisolated struct FoodCategory: Decodable, Identifiable, Sendable {
    let id: UUID
    let name: String

    private enum CodingKeys: String, CodingKey {
        case id = "uuid"
        case name
    }
}
