//
//  CartView.swift
//  Food Mart
//

import SwiftUI

struct CartView: View {
    let model: CartModel

    var body: some View {
        Group {
            if model.rows.isEmpty {
                ContentUnavailableView(
                    "Your Cart Is Empty",
                    systemImage: "cart",
                    description: Text("Add food from the catalog to see it here.")
                )
            } else {
                List(model.rows) { row in
                    CartItemRow(row: row)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Cart")
    }
}
