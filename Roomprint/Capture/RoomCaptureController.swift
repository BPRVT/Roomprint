//
//  RoomCaptureController.swift
//  Roomprint
//

import Foundation
import RoomPlan

/// Bridges RoomPlan's UIKit `RoomCaptureView` into SwiftUI and exposes the
/// scan lifecycle as observable state.
///
/// Note: `RoomCaptureViewDelegate` inherits from `NSCoding`, so the delegate
/// must be an `NSObject` that also conforms to `NSCoding` — see the stubs at
/// the bottom. This object is never actually archived.
///
/// Ownership: the SwiftUI view holds this as a `@StateObject`; the same
/// `roomCaptureView` instance is handed to `RoomCaptureViewRepresentable`.
final class RoomCaptureController: NSObject, ObservableObject {
    /// The live scanning view. Created once and reused for the session's lifetime.
    let roomCaptureView: RoomCaptureView

    @Published private(set) var isScanning = false
    /// Set once RoomPlan finishes processing the sweep into a parametric model.
    @Published private(set) var finishedRoom: CapturedRoom?
    @Published var processingError: String?

    private let configuration = RoomCaptureSession.Configuration()

    override init() {
        roomCaptureView = RoomCaptureView(frame: .zero)
        super.init()
        roomCaptureView.delegate = self
        roomCaptureView.captureSession.delegate = self
    }

    /// Required because `RoomCaptureViewDelegate` refines `NSCoding`. Unused —
    /// the controller is created programmatically, never decoded.
    required init?(coder: NSCoder) {
        fatalError("RoomCaptureController is not decodable")
    }

    func startSession() {
        finishedRoom = nil
        processingError = nil
        isScanning = true
        roomCaptureView.captureSession.run(configuration: configuration)
    }

    /// Ends the sweep and asks RoomPlan to process the result. The finished
    /// model arrives asynchronously in `captureView(didPresent:error:)`.
    func stopSession() {
        guard isScanning else { return }
        isScanning = false
        roomCaptureView.captureSession.stop()
    }
}

// MARK: - RoomCaptureViewDelegate

extension RoomCaptureController: RoomCaptureViewDelegate {
    /// Returning true lets RoomCaptureView present its polished, processed result.
    func captureView(shouldPresent roomDataForProcessing: CapturedRoomData,
                     error: Error?) -> Bool {
        true
    }

    func captureView(didPresent processedResult: CapturedRoom, error: Error?) {
        // RoomPlan delivers this on the main thread, so it's safe to publish directly.
        if let error {
            processingError = error.localizedDescription
        } else {
            finishedRoom = processedResult
        }
    }
}

// MARK: - RoomCaptureSessionDelegate

extension RoomCaptureController: RoomCaptureSessionDelegate {}

// MARK: - NSCoding (required by RoomCaptureViewDelegate; intentionally empty)

extension RoomCaptureController {
    func encode(with coder: NSCoder) {}
}
