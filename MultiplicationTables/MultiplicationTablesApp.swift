//
//  MultiplicationTablesApp.swift
//  MultiplicationTables
//
//  Created by Feyza on 17.10.2025.
//

import SwiftUI

@main
struct MultiplicationTablesApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
