//
//  ScanDetailView.swift
//  Roomprint
//

import SwiftUI

/// Detail screen: interactive 3D preview, room stats, and share / rename / delete.
struct ScanDetailView: View {
    let scan: RoomScan

    @EnvironmentObject private var store: ScanStore
    @Environment(\.dismiss) private var dismiss

    @State private var showingRename = false
    @State private var renameText = ""

    private var fileURL: URL { store.fileURL(for: scan) }

    /// The latest metadata from the store (name can change via rename).
    private var current: RoomScan {
        store.scans.first { $0.id == scan.id } ?? scan
    }

    var body: some View {
        VStack(spacing: 0) {
            USDZQuickLookView(url: fileURL)
                .background(Theme.surfaceGradient)

            statsBar
        }
        .navigationTitle(current.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ShareLink(item: fileURL) {
                        Label("Share USDZ", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        renameText = current.name
                        showingRename = true
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        store.delete(current)
                        dismiss()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Rename Room", isPresented: $showingRename) {
            TextField("Name", text: $renameText)
            Button("Cancel", role: .cancel) {}
            Button("Save") { store.rename(current, to: renameText) }
        }
    }

    private var statsBar: some View {
        HStack(spacing: 0) {
            statItem(current.floorAreaFormatted, "Area", "square.dashed")
            divider
            statItem("\(current.wallCount)", "Walls", "square.split.bottomrightquarter")
            divider
            statItem("\(current.doorCount + current.windowCount)", "Openings", "door.left.hand.open")
            divider
            statItem("\(current.objectCount)", "Objects", "shippingbox")
        }
        .padding(.vertical, 16)
        .background(.bar)
    }

    private func statItem(_ value: String, _ label: String, _ symbol: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.subheadline)
                .foregroundStyle(Theme.accent)
            Text(value)
                .font(.headline)
                .monospacedDigit()
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(.quaternary)
            .frame(width: 1, height: 32)
    }
}
