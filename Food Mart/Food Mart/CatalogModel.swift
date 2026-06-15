//
//  CatalogModel.swift
//  Food Mart
//

import Foundation
import Observation

@MainActor
@Observable
final class CatalogModel {
    private let client: CatalogClient

    private(set) var state: CatalogState = .idle

    init(client: CatalogClient = .live) {
        self.client = client
    }

    func load() async {
        if case .loading = state {
            return
        }

        let previousState = state
        state = .loading

        do {
            let catalog = try await client.load()
            try Task.checkCancellation()
            let presentedItems = catalog.presentedItems
            state = presentedItems.isEmpty ? .empty : .loaded(presentedItems)
        } catch where Task.isCancelled {
            state = previousState
        } catch {
            state = .failed
        }
    }
}
