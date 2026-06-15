//
//  CartModel.swift
//  Food Mart
//

import Observation

@MainActor
@Observable
final class CartModel {
    private(set) var rows: [CartRow] = []

    var totalUnitCount: Int {
        rows.reduce(into: 0) { count, row in
            count += row.quantity
        }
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
}
