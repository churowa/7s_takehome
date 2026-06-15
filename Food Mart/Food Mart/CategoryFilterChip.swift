//
//  CategoryFilterChip.swift
//  Food Mart
//

import SwiftUI

struct CategoryFilterChip: View {
    let category: FoodCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            if isSelected {
                Label(category.name, systemImage: "checkmark")
            } else {
                Text(category.name)
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? Color.white : Color.primary)
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(isSelected ? Color.accentColor : Color.clear, in: .capsule)
        .overlay {
            Capsule()
                .stroke(isSelected ? Color.accentColor : Color.secondary)
        }
        .contentShape(.capsule)
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}
