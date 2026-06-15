//
//  PriceSortMenu.swift
//  Food Mart
//

import SwiftUI

struct PriceSortMenu: View {
    let model: CatalogModel

    var body: some View {
        Menu("Sort by Price", systemImage: "arrow.up.arrow.down") {
            Button(action: selectAscending) {
                if model.sortOrder == .ascending {
                    Label("Lowest Price First", systemImage: "checkmark")
                } else {
                    Text("Lowest Price First")
                }
            }

            Button(action: selectDescending) {
                if model.sortOrder == .descending {
                    Label("Highest Price First", systemImage: "checkmark")
                } else {
                    Text("Highest Price First")
                }
            }
        }
    }

    private func selectAscending() {
        model.setSortOrder(.ascending)
    }

    private func selectDescending() {
        model.setSortOrder(.descending)
    }
}
