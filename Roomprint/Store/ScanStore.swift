//
//  ScanStore.swift
//  Roomprint
//

import Foundation
import RoomPlan

/// Owns the on-disk library of room models: exports new captures to USDZ,
/// records their metadata, and keeps the in-memory list in sync.
@MainActor
final class ScanStore: ObservableObject {
    @Published private(set) var scans: [RoomScan] = []

    private let fileManager = FileManager.default
    private let directory: URL
    private let metadataURL: URL

    init() {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        directory = docs.appendingPathComponent("Scans", isDirectory: true)
        metadataURL = directory.appendingPathComponent("library.json")
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        load()
    }

    /// Absolute URL of a scan's USDZ file.
    func fileURL(for scan: RoomScan) -> URL {
        directory.appendingPathComponent(scan.fileName)
    }

    // MARK: - Mutations

    /// Exports a finished capture to USDZ and prepends its metadata to the library.
    @discardableResult
    func save(room: CapturedRoom, name: String) throws -> RoomScan {
        let id = UUID()
        let fileName = "\(id.uuidString).usdz"
        let url = directory.appendingPathComponent(fileName)

        try room.export(to: url, exportOptions: .parametric)

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let scan = RoomScan(
            id: id,
            name: trimmed.isEmpty ? Self.defaultName() : trimmed,
            fileName: fileName,
            wallCount: room.walls.count,
            doorCount: room.doors.count,
            windowCount: room.windows.count,
            objectCount: room.objects.count,
            floorArea: Self.floorArea(of: room)
        )
        scans.insert(scan, at: 0)
        persist()
        return scan
    }

    func rename(_ scan: RoomScan, to newName: String) {
        guard let index = scans.firstIndex(where: { $0.id == scan.id }) else { return }
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        scans[index].name = trimmed
        persist()
    }

    func delete(_ scan: RoomScan) {
        try? fileManager.removeItem(at: fileURL(for: scan))
        scans.removeAll { $0.id == scan.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        offsets.map { scans[$0] }.forEach(delete)
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? Self.decoder.decode([RoomScan].self, from: data)
        else { return }
        // Only surface scans whose USDZ still exists — the library can outlive its files.
        scans = decoded
            .filter { fileManager.fileExists(atPath: fileURL(for: $0).path) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    private func persist() {
        guard let data = try? Self.encoder.encode(scans) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }

    // MARK: - Helpers

    private static func defaultName() -> String {
        "Room \(Date.now.formatted(date: .abbreviated, time: .shortened))"
    }

    /// Rough floor area: the summed planar footprint of every detected floor surface.
    private static func floorArea(of room: CapturedRoom) -> Double {
        room.floors.reduce(0) { total, floor in
            total + Double(floor.dimensions.x * floor.dimensions.y)
        }
    }

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()
}
