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

    var body: some Scene {
        WindowGroup {
            ContentView(model: catalogModel)
        }
    }
}
