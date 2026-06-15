//
//  ContentView.swift
//  Food Mart
//
//  Created by Francis Chary on 2026-06-15.
//

import SwiftUI

struct ContentView: View {
    let model: CatalogModel

    var body: some View {
        NavigationStack {
            Group {
                switch model.state {
                case .idle, .loading:
                    loadingView
                case .loaded(let items):
                    catalogList(items)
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
                                await model.load()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Food Mart")
        }
        .task {
            guard case .idle = model.state else {
                return
            }
            await model.load()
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

    private func catalogList(_ items: [PresentedFoodItem]) -> some View {
        List(items) { item in
            CatalogItemRow(item: item)
        }
        .listStyle(.plain)
    }
}

#Preview {
    ContentView(model: CatalogModel(client: .preview))
}
