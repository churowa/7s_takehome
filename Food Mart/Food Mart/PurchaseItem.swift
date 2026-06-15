//
//  PurchaseItem.swift
//  Food Mart
//

import Foundation

/// A grouped cart item submitted for purchase.
nonisolated struct PurchaseItem: Equatable, Sendable {
    let itemID: UUID
    let quantity: Int
}
