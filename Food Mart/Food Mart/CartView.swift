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
                if model.purchaseState == .succeeded {
                    ContentUnavailableView(
                        "Purchase Complete",
                        systemImage: "checkmark.circle",
                        description: Text("Your cart is ready for your next order.")
                    )
                } else {
                    ContentUnavailableView(
                        "Your Cart Is Empty",
                        systemImage: "cart",
                        description: Text("Add food from the catalog to see it here.")
                    )
                }
            } else {
                List {
                    ForEach(model.rows) { row in
                        CartItemRow(row: row, canRemove: model.purchaseState != .purchasing) {
                            model.removeOne(of: row.id)
                        }
                    }

                    Section("Purchase") {
                        switch model.purchaseState {
                        case .idle:
                            EmptyView()
                        case .purchasing:
                            ProgressView("Purchasing...")
                        case .succeeded:
                            Label("Previous purchase complete", systemImage: "checkmark.circle")
                                .foregroundStyle(.green)
                        case .failed:
                            Label(
                                "Purchase failed. Your cart was kept.",
                                systemImage: "exclamationmark.triangle"
                            )
                            .foregroundStyle(.red)
                        }

                        if model.purchaseState == .failed {
                            Button("Retry Purchase", systemImage: "arrow.clockwise", action: purchase)
                                .buttonStyle(.borderedProminent)
                                .disabled(model.canPurchase == false)
                        } else {
                            Button("Purchase Cart", systemImage: "creditcard", action: purchase)
                                .buttonStyle(.borderedProminent)
                                .disabled(model.canPurchase == false)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Cart")
    }

    private func purchase() {
        Task {
            await model.purchase()
        }
    }
}
