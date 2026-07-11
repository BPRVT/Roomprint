//
//  ScanCardView.swift
//  Roomprint
//

import SwiftUI

/// A single tile in the gallery grid: model thumbnail + name, date, and area.
struct ScanCardView: View {
    let scan: RoomScan
    let fileURL: URL

    @StateObject private var thumbnail = ThumbnailLoader()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            thumbnailView
                .frame(height: 130)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(scan.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(scan.floorAreaFormatted + " · " + scan.createdAtFormatted)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .onAppear {
            thumbnail.load(url: fileURL, size: CGSize(width: 300, height: 260))
        }
    }

    @ViewBuilder
    private var thumbnailView: some View {
        if let image = thumbnail.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Theme.surfaceGradient
                Image(systemName: "cube.transparent")
                    .font(.system(size: 34))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}
