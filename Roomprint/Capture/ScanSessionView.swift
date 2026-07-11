//
//  ScanSessionView.swift
//  Roomprint
//

import SwiftUI
import RoomPlan

/// Full-screen capture flow: live RoomPlan sweep → processed model → name & save.
struct ScanSessionView: View {
    @EnvironmentObject private var store: ScanStore
    @Environment(\.dismiss) private var dismiss

    @StateObject private var controller = RoomCaptureController()
    @State private var modelName = ""
    @State private var saveError: String?

    var body: some View {
        Group {
            if DeviceCapability.supportsRoomScanning {
                scanner
            } else {
                UnsupportedDeviceView(onDismiss: { dismiss() })
            }
        }
    }

    // MARK: - Scanner

    private var scanner: some View {
        ZStack(alignment: .bottom) {
            RoomCaptureViewRepresentable(controller: controller)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer()
                bottomPanel
            }
            .padding()
        }
        .onAppear { controller.startSession() }
        .onDisappear { controller.stopSession() }
        // Prevent an accidental swipe-to-dismiss from throwing away a live sweep.
        .interactiveDismissDisabled(controller.finishedRoom == nil)
        .alert("Couldn't save model",
               isPresented: .constant(saveError != nil),
               actions: { Button("OK") { saveError = nil } },
               message: { Text(saveError ?? "") })
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
            }

            Spacer()

            if controller.isScanning {
                Label("Scanning", systemImage: "dot.radiowaves.left.and.right")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
            }
        }
        .foregroundStyle(.primary)
    }

    @ViewBuilder
    private var bottomPanel: some View {
        if let room = controller.finishedRoom {
            savePanel(for: room)
        } else {
            scanningPanel
        }
    }

    private var scanningPanel: some View {
        VStack(spacing: 16) {
            Text("Move slowly around the room until every wall, door, and window is highlighted.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            Button {
                controller.stopSession()
            } label: {
                Label("Finish Scan", systemImage: "checkmark")
                    .heroButton()
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func savePanel(for room: CapturedRoom) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                stat("\(room.walls.count)", "Walls")
                stat("\(room.doors.count + room.windows.count)", "Openings")
                stat("\(room.objects.count)", "Objects")
            }

            TextField("Name this room", text: $modelName)
                .textFieldStyle(.roundedBorder)
                .submitLabel(.done)

            Button {
                save(room: room)
            } label: {
                Label("Save Model", systemImage: "square.and.arrow.down")
                    .heroButton()
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.weight(.bold)).monospacedDigit()
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func save(room: CapturedRoom) {
        do {
            try store.save(room: room, name: modelName)
            dismiss()
        } catch {
            saveError = error.localizedDescription
        }
    }
}

// MARK: - Unsupported device

/// Shown on hardware without a LiDAR scanner (or the Simulator).
struct UnsupportedDeviceView: View {
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "iphone.gen3.slash")
                .font(.system(size: 56))
                .foregroundStyle(Theme.accent)

            Text("LiDAR Required")
                .font(.title2.bold())

            Text("Roomprint scans rooms with the LiDAR sensor found on iPhone Pro and iPad Pro. This device doesn't have one.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)

            Button("Close", action: onDismiss)
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
        }
        .padding()
    }
}
