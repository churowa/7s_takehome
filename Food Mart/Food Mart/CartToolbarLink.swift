//
//  CartToolbarLink.swift
//  Food Mart
//

import SwiftUI

struct CartToolbarLink: View {
    let totalUnitCount: Int

    var body: some View {
        NavigationLink(value: AppDestination.cart) {
            HStack(spacing: 4) {
                Image(systemName: "cart")
                Text(totalUnitCount, format: .number)
                    .monospacedDigit()
            }
        }
        .accessibilityLabel("Cart, \(totalUnitCount) items")
    }
}
