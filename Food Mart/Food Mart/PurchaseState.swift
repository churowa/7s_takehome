//
//  PurchaseState.swift
//  Food Mart
//

/// The current presentation state of a cart purchase.
nonisolated enum PurchaseState: Equatable, Sendable {
    case idle
    case purchasing
    case succeeded
    case failed
}
