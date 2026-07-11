//
//  RoomScan.swift
//  Roomprint
//

import Foundation

/// Lightweight metadata describing one saved room capture.
///
/// The heavy USDZ geometry lives on disk; this struct only records the facts
/// the gallery and detail screens display, keeping the library cheap to load.
struct RoomScan: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var createdAt: Date
    /// File name of the exported USDZ inside the scans directory.
    var fileName: String

    // Quick stats captured from the CapturedRoom at save time.
    var wallCount: Int
    var doorCount: Int
    var windowCount: Int
    var objectCount: Int
    /// Approximate floor area in square meters.
    var floorArea: Double

    init(id: UUID = UUID(),
         name: String,
         createdAt: Date = .now,
         fileName: String,
         wallCount: Int = 0,
         doorCount: Int = 0,
         windowCount: Int = 0,
         objectCount: Int = 0,
         floorArea: Double = 0) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
        self.fileName = fileName
        self.wallCount = wallCount
        self.doorCount = doorCount
        self.windowCount = windowCount
        self.objectCount = objectCount
        self.floorArea = floorArea
    }

    var floorAreaFormatted: String {
        floorArea > 0 ? String(format: "%.1f m²", floorArea) : "—"
    }

    var createdAtFormatted: String {
        createdAt.formatted(date: .abbreviated, time: .shortened)
    }
}
