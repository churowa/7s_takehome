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
