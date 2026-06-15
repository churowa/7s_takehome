//
//  CatalogState.swift
//  Food Mart
//

enum CatalogState {
    case idle
    case loading
    case loaded([PresentedFoodItem])
    case empty
    case failed
}
