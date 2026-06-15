//
//  CatalogView.swift
//  Food Mart
//

import SwiftUI

struct CatalogView: View {
    let catalogModel: CatalogModel
    let cartModel: CartModel
    let items: [PresentedFoodItem]

    var body: some View {
        VStack(spacing: 0) {
            CategoryFilterBar(model: catalogModel)

            if items.isEmpty && catalogModel.hasActiveCategoryFilters {
                ContentUnavailableView {
                    Label("No Matching Food", systemImage: "line.3.horizontal.decrease.circle")
                } description: {
                    Text("No food matches the selected categories.")
                } actions: {
                    Button("Clear Filters", action: catalogModel.clearCategoryFilters)
                        .buttonStyle(.borderedProminent)
                }
            } else {
                List(items) { item in
                    CatalogItemRow(item: item) {
                        cartModel.add(item)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}
