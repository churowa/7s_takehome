//
//  PresentedFoodItem.swift
//  Food Mart
//

import Foundation

nonisolated struct PresentedFoodItem: Identifiable, Sendable {
    let id: UUID
    let name: String
    let price: Decimal
    let categoryName: String
    let imageURL: URL
}
