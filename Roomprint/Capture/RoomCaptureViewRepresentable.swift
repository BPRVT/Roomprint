//
//  RoomCaptureViewRepresentable.swift
//  Roomprint
//

import SwiftUI
import RoomPlan

/// Thin SwiftUI wrapper around the RoomPlan `RoomCaptureView`. The controller
/// owns the view and its session, so this representable stays stateless.
struct RoomCaptureViewRepresentable: UIViewRepresentable {
    let controller: RoomCaptureController

    func makeUIView(context: Context) -> RoomCaptureView {
        controller.roomCaptureView
    }

    func updateUIView(_ uiView: RoomCaptureView, context: Context) {}
}
