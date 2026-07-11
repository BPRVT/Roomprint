//
//  ContentView.swift
//  Roomprint
//

import SwiftUI

/// Root scene. Everything hangs off the gallery of saved room models.
struct ContentView: View {
    var body: some View {
        GalleryView()
    }
}

#Preview {
    ContentView()
        .environmentObject(ScanStore())
}
