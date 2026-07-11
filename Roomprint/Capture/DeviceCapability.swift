//
//  DeviceCapability.swift
//  Roomprint
//

import RoomPlan

/// RoomPlan requires a LiDAR-equipped device (iPhone Pro / iPad Pro).
/// Gate the capture flow on this so the Simulator and older phones fail gracefully.
enum DeviceCapability {
    static var supportsRoomScanning: Bool {
        RoomCaptureSession.isSupported
    }
}
