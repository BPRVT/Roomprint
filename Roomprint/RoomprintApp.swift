//
//  RoomprintApp.swift
//  Roomprint
//
//  Sweep a room, keep the model.
//

import SwiftUI

@main
struct RoomprintApp: App {
    /// A single source of truth for every saved room, shared through the environment.
    @StateObject private var store = ScanStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Theme.accent)
        }
    }
}
