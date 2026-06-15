//
//  Food_MartTests.swift
//  Food MartTests
//
//  Created by Francis Chary on 2026-06-15.
//

import Foundation
import Testing
@testable import Food_Mart

@MainActor
struct CatalogModelTests {
    @Test("Loading starts with a pending presentation state")
    func loadPresentsLoadingStateWhilePending() async {
        let load = PendingCatalogLoad()
        let sut = CatalogModel(client: CatalogClient(load: load.callAsFunction))

        let task = Task {
            await sut.load()
        }
        await load.waitUntilCalled()

        guard case .loading = sut.state else {
            Issue.record("Expected loading state while the catalog request is pending.")
            await load.resume(returning: Catalog(items: [], categories: []))
            await task.value
            return
        }

        await load.resume(returning: Catalog(items: [], categories: []))
        await task.value
    }

    @Test("Loading while a request is pending does not start another request")
    func overlappingLoadDoesNotStartAnotherRequest() async {
        let firstCatalog = Catalog(
            items: [
                foodItem(id: uuid(1), name: "Bananas", price: 1.49, categoryID: uuid(10)),
            ],
            categories: [FoodCategory(id: uuid(10), name: "Produce")]
        )
        let unintendedSecondCatalog = Catalog(
            items: [
                foodItem(id: uuid(2), name: "Milk", price: 4.49, categoryID: uuid(20)),
            ],
            categories: [FoodCategory(id: uuid(20), name: "Dairy")]
        )
        let load = FirstPendingCatalogLoad(subsequentCatalog: unintendedSecondCatalog)
        let sut = CatalogModel(client: CatalogClient(load: load.callAsFunction))

        let firstTask = Task {
            await sut.load()
        }
        await load.waitUntilFirstCall()

        await sut.load()

        #expect(await load.callCount == 1)
        guard case .loading = sut.state else {
            Issue.record("Expected the pending load to keep ownership of presentation state.")
            await load.resumeFirst(returning: firstCatalog)
            await firstTask.value
            return
        }

        await load.resumeFirst(returning: firstCatalog)
        await firstTask.value

        guard case .loaded(let items) = sut.state else {
            Issue.record("Expected the original pending load to present its result.")
            return
        }
        #expect(items.map(\.id) == [uuid(1)])
    }

    @Test("A cancelled load does not commit a non-cooperative client's result")
    func cancellationBeforeClientReturnsDoesNotCommitLoadedState() async {
        let load = PendingCatalogLoad()
        let sut = CatalogModel(client: CatalogClient(load: load.callAsFunction))
        let catalog = Catalog(
            items: [
                foodItem(id: uuid(1), name: "Bananas", price: 1.49, categoryID: uuid(10)),
            ],
            categories: [FoodCategory(id: uuid(10), name: "Produce")]
        )

        let task = Task {
            await sut.load()
        }
        await load.waitUntilCalled()

        task.cancel()
        await load.resume(returning: catalog)
        await task.value

        guard case .idle = sut.state else {
            Issue.record("Expected cancellation to preserve the state from before loading.")
            return
        }
    }

    @Test("A successful load presents every catalog item")
    func successfulLoadPresentsCatalogItems() async {
        let catalog = Catalog(
            items: [
                foodItem(id: uuid(1), name: "Bananas", price: 1.49, categoryID: uuid(10)),
                foodItem(id: uuid(2), name: "Milk", price: 4.49, categoryID: uuid(20)),
            ],
            categories: [
                FoodCategory(id: uuid(10), name: "Produce"),
                FoodCategory(id: uuid(20), name: "Dairy"),
            ]
        )
        let sut = CatalogModel(client: CatalogClient { catalog })

        await sut.load()

        guard case .loaded(let items) = sut.state else {
            Issue.record("Expected a loaded catalog, received \(sut.state).")
            return
        }

        #expect(items.map(\.id) == [uuid(1), uuid(2)])
    }

    @Test("An empty response presents the catalog empty state")
    func emptyLoadPresentsEmptyState() async {
        let sut = CatalogModel(client: CatalogClient {
            Catalog(items: [], categories: [])
        })

        await sut.load()

        guard case .empty = sut.state else {
            Issue.record("Expected an empty catalog, received \(sut.state).")
            return
        }
    }

    @Test("A failed response presents the catalog failure state")
    func failedLoadPresentsFailureState() async {
        let sut = CatalogModel(client: CatalogClient {
            throw CatalogLoadFailure.unavailable
        })

        await sut.load()

        guard case .failed = sut.state else {
            Issue.record("Expected a failed catalog, received \(sut.state).")
            return
        }
    }

    @Test("Loading again retries after a failure")
    func retryAfterFailurePresentsCatalog() async {
        let itemID = uuid(1)
        let client = CatalogClient.sequence(
            .failure(CatalogLoadFailure.unavailable),
            .success(
                Catalog(
                    items: [
                        foodItem(id: itemID, name: "Bread", price: 3.99, categoryID: uuid(10)),
                    ],
                    categories: [FoodCategory(id: uuid(10), name: "Bakery")]
                )
            )
        )
        let sut = CatalogModel(client: client)

        await sut.load()
        guard case .failed = sut.state else {
            Issue.record("Expected the first request to fail before retrying.")
            return
        }

        await sut.load()

        guard case .loaded(let items) = sut.state else {
            Issue.record("Expected retry to load the catalog, received \(sut.state).")
            return
        }

        #expect(items.map(\.id) == [itemID])
    }
}

struct CatalogPresentationTests {
    @Test("Food items resolve their category names")
    func itemsResolveCategoryNames() throws {
        let catalog = Catalog(
            items: [
                foodItem(id: uuid(1), name: "Bananas", price: 1.49, categoryID: uuid(10)),
                foodItem(id: uuid(2), name: "Milk", price: 4.49, categoryID: uuid(20)),
            ],
            categories: [
                FoodCategory(id: uuid(10), name: "Produce"),
                FoodCategory(id: uuid(20), name: "Dairy"),
            ]
        )

        let items = catalog.presentedItems

        let banana = try #require(items.first { $0.id == uuid(1) })
        #expect(banana.name == "Bananas")
        #expect(banana.price == 1.49)
        #expect(banana.categoryName == "Produce")
        #expect(banana.imageURL == imageURL(for: uuid(1)))

        let milk = try #require(items.first { $0.id == uuid(2) })
        #expect(milk.categoryName == "Dairy")
    }

    @Test("An unresolved category keeps the item visible with a fallback")
    func unresolvedCategoryUsesFallbackName() throws {
        let catalog = Catalog(
            items: [
                foodItem(id: uuid(1), name: "Mystery Snack", price: 2.50, categoryID: uuid(99)),
            ],
            categories: []
        )

        let item = try #require(catalog.presentedItems.first)

        #expect(item.name == "Mystery Snack")
        #expect(item.categoryName == "Unknown category")
    }
}

private enum CatalogLoadFailure: Error {
    case unavailable
}

private actor PendingCatalogLoad {
    private var continuation: CheckedContinuation<Catalog, Never>?
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func callAsFunction() async throws -> Catalog {
        for waiter in waiters {
            waiter.resume()
        }
        waiters.removeAll()

        return await withCheckedContinuation { continuation in
            self.continuation = continuation
        }
    }

    func waitUntilCalled() async {
        guard continuation == nil else {
            return
        }

        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }

    func resume(returning catalog: Catalog) {
        continuation?.resume(returning: catalog)
        continuation = nil
    }
}

private actor FirstPendingCatalogLoad {
    private let subsequentCatalog: Catalog
    private var firstContinuation: CheckedContinuation<Catalog, Never>?
    private var firstCallWaiters: [CheckedContinuation<Void, Never>] = []
    private(set) var callCount = 0

    init(subsequentCatalog: Catalog) {
        self.subsequentCatalog = subsequentCatalog
    }

    func callAsFunction() async throws -> Catalog {
        callCount += 1

        guard callCount == 1 else {
            return subsequentCatalog
        }

        for waiter in firstCallWaiters {
            waiter.resume()
        }
        firstCallWaiters.removeAll()

        return await withCheckedContinuation { continuation in
            firstContinuation = continuation
        }
    }

    func waitUntilFirstCall() async {
        guard callCount == 0 else {
            return
        }

        await withCheckedContinuation { continuation in
            firstCallWaiters.append(continuation)
        }
    }

    func resumeFirst(returning catalog: Catalog) {
        firstContinuation?.resume(returning: catalog)
        firstContinuation = nil
    }
}

private extension CatalogClient {
    static func sequence(
        _ outcomes: Result<Catalog, any Error>...
    ) -> CatalogClient {
        let sequence = CatalogLoadSequence(outcomes: outcomes)
        return CatalogClient(load: sequence.next)
    }
}

private actor CatalogLoadSequence {
    private var outcomes: [Result<Catalog, any Error>]

    init(outcomes: [Result<Catalog, any Error>]) {
        self.outcomes = outcomes
    }

    func next() async throws -> Catalog {
        guard outcomes.isEmpty == false else {
            throw CatalogLoadFailure.unavailable
        }

        return try outcomes.removeFirst().get()
    }
}

private func foodItem(
    id: UUID,
    name: String,
    price: Decimal,
    categoryID: UUID
) -> FoodItem {
    FoodItem(
        id: id,
        name: name,
        price: price,
        categoryID: categoryID,
        imageURL: imageURL(for: id)
    )
}

private func imageURL(for id: UUID) -> URL {
    URL(string: "https://example.com/images/\(id.uuidString).png")
        ?? URL(fileURLWithPath: "/images/\(id.uuidString).png")
}

private func uuid(_ finalByte: UInt8) -> UUID {
    UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, finalByte))
}
