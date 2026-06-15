//
//  PurchaseClient.swift
//  Food Mart
//

/// Submits grouped cart items to the purchase service.
nonisolated struct PurchaseClient: Sendable {
    var purchase: @Sendable (_ items: [PurchaseItem]) async throws -> Void
}

extension PurchaseClient {
    /// The purchase client used by the running app.
    nonisolated static let live = PurchaseClient { _ in
        #if DEBUG
        try await Task.sleep(for: .milliseconds(500))
        #else
        throw PurchaseClientError.unavailable
        #endif
    }
}
