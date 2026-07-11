//
//  GalleryView.swift
//  Roomprint
//

import SwiftUI

/// Home screen: a grid of every saved room model, with the entry point to scanning.
struct GalleryView: View {
    @EnvironmentObject private var store: ScanStore
    @State private var showingScanner = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack {
            Group {
                if store.scans.isEmpty {
                    EmptyGalleryView { showingScanner = true }
                } else {
                    grid
                }
            }
            .navigationTitle("Roomprint")
            .navigationDestination(for: RoomScan.self) { scan in
                ScanDetailView(scan: scan)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingScanner = true
                    } label: {
                        Image(systemName: "plus.viewfinder")
                            .font(.headline)
                    }
                    .accessibilityLabel("New Scan")
                }
            }
            .fullScreenCover(isPresented: $showingScanner) {
                ScanSessionView()
                    .environmentObject(store)
            }
        }
    }

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(store.scans) { scan in
                    NavigationLink(value: scan) {
                        ScanCardView(scan: scan, fileURL: store.fileURL(for: scan))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            store.delete(scan)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Empty state

struct EmptyGalleryView: View {
    let onScan: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Theme.surfaceGradient)
                    .frame(width: 140, height: 140)
                Image(systemName: "arkit")
                    .font(.system(size: 60))
                    .foregroundStyle(Theme.brandGradient)
            }

            VStack(spacing: 8) {
                Text("Scan Your First Room")
                    .font(.title2.bold())
                Text("Sweep your phone across a room and Roomprint turns it into a shareable 3D model.")
                    .font(.callout)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 40)
            }

            Button(action: onScan) {
                Label("Start Scanning", systemImage: "plus.viewfinder")
                    .heroButton()
            }
            .padding(.horizontal, 40)
        }
    }
}
