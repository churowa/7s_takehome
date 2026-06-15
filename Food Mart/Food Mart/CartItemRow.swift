//
//  CartItemRow.swift
//  Food Mart
//

import SwiftUI

struct CartItemRow: View {
    let row: CartRow
    let canRemove: Bool
    let removeOne: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: row.imageURL) { phase in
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
                Text(row.name)
                    .font(.headline)

                Text(row.unitPrice, format: .currency(code: "USD"))
                    .font(.subheadline.weight(.semibold))

                Text("Quantity: \(row.quantity)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("Remove One", systemImage: "minus.circle", action: removeOne)
                    .buttonStyle(.borderless)
                    .disabled(canRemove == false)
                    .accessibilityLabel("Remove one \(row.name)")
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}
