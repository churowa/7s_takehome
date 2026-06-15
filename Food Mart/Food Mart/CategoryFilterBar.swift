//
//  CategoryFilterBar.swift
//  Food Mart
//

import SwiftUI

struct CategoryFilterBar: View {
    let model: CatalogModel

    var body: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 8) {
                    ForEach(model.categories) { category in
                        CategoryFilterChip(
                            category: category,
                            isSelected: model.selectedCategoryIDs.contains(category.id)
                        ) {
                            model.setCategory(
                                category.id,
                                selected: !model.selectedCategoryIDs.contains(category.id)
                            )
                        }
                    }
                }
            }
            .frame(height: 45)
            .scrollIndicators(.hidden)

            if model.hasActiveCategoryFilters {
                Button("Clear", action: model.clearCategoryFilters)
                    .frame(minHeight: 44)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }
}
