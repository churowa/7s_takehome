//
//  CatalogItemRow.swift
//  Food Mart
//

import SwiftUI

struct CatalogItemRow: View {
    let item: PresentedFoodItem
    let addToCart: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: item.imageURL) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.quaternary)
                }
            }
            .frame(width: 88, height: 88)
            .clipShape(.rect(cornerRadius: 12))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.headline)

                Text(item.categoryName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(item.price, format: .currency(code: "USD"))
                    .font(.subheadline.weight(.semibold))

                Button("Add to Cart", systemImage: "cart.badge.plus", action: addToCart)
                    .buttonStyle(.bordered)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}
