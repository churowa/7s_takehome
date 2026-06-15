//
//  CartModelTests.swift
//  Food MartTests
//

import Foundation
import Testing
@testable import Food_Mart

@MainActor
struct CartModelTests {
    @Test("Adding one item creates one cart row")
    func addingOneItemCreatesOneRow() throws {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel()

        sut.add(item)

        let row = try #require(sut.rows.first)
        #expect(sut.rows.count == 1)
        #expect(row.id == item.id)
        #expect(row.quantity == 1)
    }

    @Test("Adding the same item repeatedly groups it and increments its quantity")
    func repeatedAdditionsIncrementQuantity() throws {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel()

        sut.add(item)
        sut.add(item)

        let row = try #require(sut.rows.first)
        #expect(sut.rows.count == 1)
        #expect(row.id == item.id)
        #expect(row.quantity == 2)
    }

    @Test("Adding different items creates distinct cart rows")
    func differentItemsCreateDistinctRows() {
        let apples = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let bread = presentedItem(id: itemID(2), name: "Bread", price: 3.99)
        let sut = CartModel()

        sut.add(apples)
        sut.add(bread)

        #expect(sut.rows.map(\.id) == [apples.id, bread.id])
        #expect(sut.rows.map(\.quantity) == [1, 1])
    }

    @Test("The total unit count sums quantities rather than distinct rows")
    func totalUnitCountSumsQuantities() {
        let apples = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let bread = presentedItem(id: itemID(2), name: "Bread", price: 3.99)
        let sut = CartModel()

        sut.add(apples)
        sut.add(apples)
        sut.add(bread)

        #expect(sut.totalUnitCount == 3)
    }

    @Test("Cart rows preserve the catalog data needed for presentation")
    func rowsPreserveCatalogPresentationData() throws {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel()

        sut.add(item)

        let row = try #require(sut.rows.first)
        #expect(row.name == item.name)
        #expect(row.unitPrice == item.price)
        #expect(row.imageURL == item.imageURL)
        #expect(row.quantity == 1)
    }

    @Test("Removing one unit decrements its quantity and the total unit count")
    func removingOneUnitDecrementsQuantityAndTotalCount() throws {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel()
        sut.add(item)
        sut.add(item)

        sut.removeOne(of: item.id)

        let row = try #require(sut.rows.first)
        #expect(row.quantity == 1)
        #expect(sut.totalUnitCount == 1)
    }

    @Test("Removing the final unit removes its cart row and updates the total unit count")
    func removingFinalUnitRemovesRowAndUpdatesTotalCount() {
        let apples = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let bread = presentedItem(id: itemID(2), name: "Bread", price: 3.99)
        let sut = CartModel()
        sut.add(apples)
        sut.add(bread)

        sut.removeOne(of: apples.id)

        #expect(sut.rows.map(\.id) == [bread.id])
        #expect(sut.totalUnitCount == 1)
    }

    @Test("Purchase is available only when the cart contains items")
    func purchaseAvailabilityTracksCartContents() {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel()

        #expect(sut.canPurchase == false)

        sut.add(item)
        #expect(sut.canPurchase)

        sut.removeOne(of: item.id)
        #expect(sut.canPurchase == false)
    }

    @Test("Purchase sends grouped item quantities and clears the cart after success")
    func successfulPurchaseSendsQuantitiesAndClearsCart() async {
        let apples = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let bread = presentedItem(id: itemID(2), name: "Bread", price: 3.99)
        let recorder = PurchaseRecorder()
        let sut = CartModel(
            purchaseClient: PurchaseClient { items in
                await recorder.purchase(items)
            }
        )
        sut.add(apples)
        sut.add(apples)
        sut.add(bread)

        await sut.purchase()

        #expect(
            await recorder.recordedItems == [
                PurchaseItem(itemID: apples.id, quantity: 2),
                PurchaseItem(itemID: bread.id, quantity: 1),
            ]
        )
        #expect(sut.rows.isEmpty)
        #expect(sut.totalUnitCount == 0)
        #expect(sut.purchaseState == .succeeded)
    }

    @Test("A pending purchase shows progress and prevents duplicate submissions")
    func pendingPurchaseShowsProgressAndPreventsDuplicateSubmissions() async {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let purchase = PendingPurchase()
        let sut = CartModel(
            purchaseClient: PurchaseClient { items in
                await purchase.callAsFunction(items)
            }
        )
        sut.add(item)

        let firstTask = Task {
            await sut.purchase()
        }
        await purchase.waitUntilCalled()

        #expect(sut.purchaseState == .purchasing)
        #expect(sut.canPurchase == false)
        #expect(sut.rows.map(\.id) == [item.id])

        await sut.purchase()

        #expect(await purchase.callCount == 1)

        await purchase.resume()
        await firstTask.value
    }

    @Test("A pending purchase prevents submitted units from being removed")
    func pendingPurchasePreventsRemoval() async {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let purchase = PendingPurchase()
        let sut = CartModel(
            purchaseClient: PurchaseClient { items in
                await purchase.callAsFunction(items)
            }
        )
        sut.add(item)

        let task = Task {
            await sut.purchase()
        }
        await purchase.waitUntilCalled()

        sut.removeOne(of: item.id)

        #expect(sut.rows.map(\.id) == [item.id])
        #expect(sut.totalUnitCount == 1)

        await purchase.resume()
        await task.value
    }

    @Test("A completed purchase does not clear units added after submission")
    func completedPurchasePreservesUnitsAddedAfterSubmission() async throws {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let purchase = PendingPurchase()
        let sut = CartModel(
            purchaseClient: PurchaseClient { items in
                await purchase.callAsFunction(items)
            }
        )
        sut.add(item)

        let task = Task {
            await sut.purchase()
        }
        await purchase.waitUntilCalled()

        sut.add(item)
        await purchase.resume()
        await task.value

        let row = try #require(sut.rows.first)
        #expect(row.quantity == 1)
        #expect(sut.totalUnitCount == 1)
        #expect(sut.purchaseState == .succeeded)
    }

    @Test("A failed purchase preserves the cart and remains available to retry")
    func failedPurchasePreservesCartAndAllowsRetry() async {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let sut = CartModel(
            purchaseClient: PurchaseClient { _ in
                throw PurchaseFailure.declined
            }
        )
        sut.add(item)

        await sut.purchase()

        #expect(sut.rows.map(\.id) == [item.id])
        #expect(sut.totalUnitCount == 1)
        #expect(sut.purchaseState == .failed)
        #expect(sut.canPurchase)
    }

    @Test("Retrying after a failure can complete the purchase")
    func retryAfterFailureCanSucceed() async {
        let item = presentedItem(id: itemID(1), name: "Apples", price: 2.49)
        let purchase = PurchaseSequence(
            outcomes: [
                .failure(PurchaseFailure.declined),
                .success(()),
            ]
        )
        let sut = CartModel(
            purchaseClient: PurchaseClient { items in
                try await purchase.callAsFunction(items)
            }
        )
        sut.add(item)

        await sut.purchase()
        await sut.purchase()

        #expect(await purchase.callCount == 2)
        #expect(sut.rows.isEmpty)
        #expect(sut.purchaseState == .succeeded)
    }
}

private enum PurchaseFailure: Error {
    case declined
}

private actor PurchaseRecorder {
    private(set) var recordedItems: [PurchaseItem] = []

    func purchase(_ items: [PurchaseItem]) {
        recordedItems = items
    }
}

private actor PendingPurchase {
    private var continuations: [CheckedContinuation<Void, Never>] = []
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private(set) var callCount = 0

    func callAsFunction(_ items: [PurchaseItem]) async {
        callCount += 1

        for waiter in waiters {
            waiter.resume()
        }
        waiters.removeAll()

        await withCheckedContinuation { continuation in
            continuations.append(continuation)
        }
    }

    func waitUntilCalled() async {
        guard callCount == 0 else {
            return
        }

        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }

    func resume() {
        for continuation in continuations {
            continuation.resume()
        }
        continuations.removeAll()
    }
}

private actor PurchaseSequence {
    private var outcomes: [Result<Void, any Error>]
    private(set) var callCount = 0

    init(outcomes: [Result<Void, any Error>]) {
        self.outcomes = outcomes
    }

    func callAsFunction(_ items: [PurchaseItem]) async throws {
        callCount += 1

        guard outcomes.isEmpty == false else {
            throw PurchaseFailure.declined
        }

        try outcomes.removeFirst().get()
    }
}

private func presentedItem(
    id: UUID,
    name: String,
    price: Decimal
) -> PresentedFoodItem {
    PresentedFoodItem(
        id: id,
        name: name,
        price: price,
        categoryName: "Test category",
        imageURL: URL(fileURLWithPath: "/images/\(id.uuidString).png")
    )
}

private func itemID(_ finalByte: UInt8) -> UUID {
    UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, finalByte))
}
