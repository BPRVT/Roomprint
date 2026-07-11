//
//  ThumbnailLoader.swift
//  Roomprint
//

import SwiftUI
import QuickLookThumbnailing

/// Renders a preview image of a USDZ model via QuickLook and caches it, so the
/// gallery grid shows real geometry instead of a generic placeholder.
@MainActor
final class ThumbnailLoader: ObservableObject {
    @Published var image: UIImage?

    private static let cache = NSCache<NSURL, UIImage>()

    func load(url: URL, size: CGSize) {
        if let cached = Self.cache.object(forKey: url as NSURL) {
            image = cached
            return
        }

        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: size,
            scale: UIScreen.main.scale,
            representationTypes: .thumbnail
        )

        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { representation, _ in
            guard let representation else { return }
            let uiImage = representation.uiImage
            Task { @MainActor in
                Self.cache.setObject(uiImage, forKey: url as NSURL)
                self.image = uiImage
            }
        }
    }
}
