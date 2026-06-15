//
//  CartRow.swift
//  Food Mart
//

import Foundation

nonisolated struct CartRow: Identifiable, Sendable {
    let id: UUID
    let name: String
    let unitPrice: Decimal
    let imageURL: URL
    let quantity: Int
}
