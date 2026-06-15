//
//  CartModel.swift
//  Food Mart
//

import Observation

@MainActor
@Observable
final class CartModel {
    private let purchaseClient: PurchaseClient

    private(set) var rows: [CartRow] = []
    private(set) var purchaseState: PurchaseState = .idle

    var totalUnitCount: Int {
        rows.reduce(into: 0) { count, row in
            count += row.quantity
        }
    }

    var canPurchase: Bool {
        rows.isEmpty == false && purchaseState != .purchasing
    }

    init(purchaseClient: PurchaseClient = .live) {
        self.purchaseClient = purchaseClient
    }

    func add(_ item: PresentedFoodItem) {
        guard let index = rows.firstIndex(where: { $0.id == item.id }) else {
            rows.append(
                CartRow(
                    id: item.id,
                    name: item.name,
                    unitPrice: item.price,
                    imageURL: item.imageURL,
                    quantity: 1
                )
            )
            return
        }

        let row = rows[index]
        rows[index] = CartRow(
            id: row.id,
            name: row.name,
            unitPrice: row.unitPrice,
            imageURL: row.imageURL,
            quantity: row.quantity + 1
        )
    }

    func removeOne(of itemID: CartRow.ID) {
        guard purchaseState != .purchasing else {
            return
        }

        guard let index = rows.firstIndex(where: { $0.id == itemID }) else {
            return
        }

        let row = rows[index]

        guard row.quantity > 1 else {
            rows.remove(at: index)
            return
        }

        rows[index] = CartRow(
            id: row.id,
            name: row.name,
            unitPrice: row.unitPrice,
            imageURL: row.imageURL,
            quantity: row.quantity - 1
        )
    }

    func purchase() async {
        guard canPurchase else {
            return
        }

        let purchasedItems = rows.map {
            PurchaseItem(itemID: $0.id, quantity: $0.quantity)
        }
        purchaseState = .purchasing

        do {
            try await purchaseClient.purchase(purchasedItems)
            try Task.checkCancellation()
            removePurchasedItems(purchasedItems)
            purchaseState = .succeeded
        } catch {
            purchaseState = .failed
        }
    }

    private func removePurchasedItems(_ purchasedItems: [PurchaseItem]) {
        for purchasedItem in purchasedItems {
            guard let index = rows.firstIndex(where: { $0.id == purchasedItem.itemID }) else {
                continue
            }

            let row = rows[index]
            let remainingQuantity = row.quantity - purchasedItem.quantity

            guard remainingQuantity > 0 else {
                rows.remove(at: index)
                continue
            }

            rows[index] = CartRow(
                id: row.id,
                name: row.name,
                unitPrice: row.unitPrice,
                imageURL: row.imageURL,
                quantity: remainingQuantity
            )
        }
    }
}
