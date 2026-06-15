//
//  CatalogView.swift
//  Food Mart
//

import SwiftUI

struct CatalogView: View {
    let model: CatalogModel
    let items: [PresentedFoodItem]

    var body: some View {
        VStack(spacing: 0) {
            CategoryFilterBar(model: model)

            if items.isEmpty && model.hasActiveCategoryFilters {
                ContentUnavailableView {
                    Label("No Matching Food", systemImage: "line.3.horizontal.decrease.circle")
                } description: {
                    Text("No food matches the selected categories.")
                } actions: {
                    Button("Clear Filters", action: model.clearCategoryFilters)
                        .buttonStyle(.borderedProminent)
                }
            } else {
                List(items) { item in
                    CatalogItemRow(item: item)
                }
                .listStyle(.plain)
            }
        }
    }
}
