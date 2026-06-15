//
//  ContentView.swift
//  Food Mart
//
//  Created by Francis Chary on 2026-06-15.
//

import SwiftUI

struct ContentView: View {
    let catalogModel: CatalogModel
    let cartModel: CartModel

    var body: some View {
        NavigationStack {
            Group {
                switch catalogModel.state {
                case .idle, .loading:
                    loadingView
                case .loaded(let items):
                    CatalogView(
                        catalogModel: catalogModel,
                        cartModel: cartModel,
                        items: items
                    )
                case .empty:
                    ContentUnavailableView(
                        "No Food Available",
                        systemImage: "basket",
                        description: Text("Check back later for new items.")
                    )
                case .failed:
                    ContentUnavailableView {
                        Label("Unable to Load Food", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text("Check your connection and try again.")
                    } actions: {
                        Button("Retry") {
                            Task {
                                await catalogModel.load()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Food Mart")
            .toolbar {
                if case .loaded = catalogModel.state {
                    ToolbarItem(placement: .topBarTrailing) {
                        PriceSortMenu(model: catalogModel)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    CartToolbarLink(totalUnitCount: cartModel.totalUnitCount)
                }
            }
            .navigationDestination(for: AppDestination.self) { destination in
                switch destination {
                case .cart:
                    CartView(model: cartModel)
                }
            }
        }
        .task {
            guard case .idle = catalogModel.state else {
                return
            }
            await catalogModel.load()
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Loading food...")
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ContentView(
        catalogModel: CatalogModel(client: .preview),
        cartModel: CartModel()
    )
}
