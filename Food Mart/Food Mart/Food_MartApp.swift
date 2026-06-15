//
//  Food_MartApp.swift
//  Food Mart
//
//  Created by Francis Chary on 2026-06-15.
//

import SwiftUI

@main
struct Food_MartApp: App {
    @State private var catalogModel = CatalogModel()
    @State private var cartModel = CartModel()

    var body: some Scene {
        WindowGroup {
            ContentView(catalogModel: catalogModel, cartModel: cartModel)
        }
    }
}
