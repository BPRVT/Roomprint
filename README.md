# Roomprint

**Sweep a room, keep the model.**

Roomprint turns any room into a shareable 3D model. Point your phone, walk the space, and Apple's LiDAR scanner reconstructs the walls, doors, windows, and furniture into a clean parametric model you can orbit, view in AR, and export as a standard **USDZ** file.

<!-- Drop your demo recording here — a phone sweeping a room, then the finished 3D model spinning, is the money shot. -->
<p align="center">
  <img src="demo.gif" alt="Scanning a room and exporting a 3D model" width="280">
</p>

---

## Highlights

- 📐 **One-sweep capture** — live, guided scanning powered by Apple **RoomPlan**. RoomPlan handles the geometry; Roomprint builds the flow around it.
- 🧊 **Interactive 3D preview** — every saved room opens in QuickLook: pinch, orbit, and drop it into your real space in **AR**.
- 🖼️ **Model gallery** — a grid of past scans with real **USDZ thumbnails** rendered by `QLThumbnailGenerator`, plus per-room stats (floor area, walls, openings, objects).
- 📤 **Export & share** — hand off the `.usdz` to Messages, Files, AirDrop, or any 3D tool with a native share sheet.
- 🧭 **Graceful degradation** — non-LiDAR devices and the Simulator get a clear "LiDAR required" screen instead of a crash.

## How it works

```
┌─────────────┐   RoomCaptureView    ┌────────────────────┐   .export(.parametric)   ┌────────────┐
│  Live sweep │ ───────────────────► │  CapturedRoom model │ ───────────────────────► │  room.usdz │
└─────────────┘   (ARKit + LiDAR)    └────────────────────┘                          └────────────┘
        │                                                                                    │
        │                                                                                    ▼
        └──────────────── metadata (area, walls, objects) ──────────────►  ScanStore  ◄── gallery + QuickLook
```

1. **Capture** — `RoomCaptureController` wraps RoomPlan's `RoomCaptureSession` and exposes the scan lifecycle as observable state. `ScanSessionView` drives the UX: guided sweep → "Finish Scan" → processed model → name & save.
2. **Persist** — `ScanStore` exports the finished `CapturedRoom` to a USDZ in the app's Documents directory and records lightweight metadata (`RoomScan`) in a JSON library. The gallery loads instantly because it never touches the heavy geometry until you open a model.
3. **Browse & share** — `GalleryView` shows cached thumbnails; `ScanDetailView` embeds a `QLPreviewController` for the full 3D/AR experience and offers rename, share, and delete.

## Architecture

Plain **SwiftUI + MVVM**, no third-party dependencies.

```
Roomprint/
├─ RoomprintApp.swift          App entry, injects the shared ScanStore
├─ ContentView.swift            Roots the gallery
├─ Models/
│  └─ RoomScan.swift            Codable metadata for a saved room
├─ Store/
│  └─ ScanStore.swift           USDZ export + on-disk library (source of truth)
├─ Capture/
│  ├─ DeviceCapability.swift    LiDAR support gate
│  ├─ RoomCaptureController.swift        RoomPlan bridge + scan state
│  ├─ RoomCaptureViewRepresentable.swift UIViewRepresentable wrapper
│  └─ ScanSessionView.swift     Full-screen capture flow
├─ Gallery/
│  ├─ GalleryView.swift         Grid + empty state + scan entry point
│  ├─ ScanCardView.swift        Thumbnail tile
│  └─ ScanDetailView.swift      3D preview, stats, share/rename/delete
├─ QuickLook/
│  └─ USDZQuickLookView.swift   QLPreviewController wrapper
└─ Support/
   ├─ Theme.swift               Shared palette + button style
   └─ ThumbnailLoader.swift     Cached QLThumbnailGenerator renders
```

## Notes from building it

A few decisions worth calling out:

- **The `NSCoding` gotcha.** RoomPlan's `RoomCaptureViewDelegate` refines `NSCoding`, so the delegate can't just be a plain `ObservableObject` — it has to be an `NSObject` that also satisfies `NSCoding`. Most sample code sidesteps this by making a `UIViewController` the delegate; `RoomCaptureController` handles it directly with intentional stubs and a comment explaining why.
- **The gallery stays cheap.** The JSON library only stores metadata (`RoomScan`); the heavy USDZ geometry and thumbnails load lazily. The list opens instantly no matter how many rooms are saved, and stale entries whose files were deleted are filtered out on load.
- **Thumbnails without the cost.** Grid tiles render real model previews via `QLThumbnailGenerator`, cached in an `NSCache` so scrolling never re-renders geometry.

## Frameworks

`RoomPlan` · `ARKit` · `QuickLook` · `QuickLookThumbnailing` · `SwiftUI`

## Requirements

- iOS **17.0+**
- A **LiDAR-equipped device**: iPhone 12 Pro / Pro Max or newer Pro, or an iPad Pro (2020+). RoomPlan does **not** run in the Simulator.
- Xcode 15+

## Running it

1. Open `Roomprint.xcodeproj`.
2. Set your own Team under **Signing & Capabilities** (the bundle id is `com.example.Roomprint` — change it to yours).
3. Select a physical LiDAR device and run.
4. Tap **Start Scanning**, walk the room until surfaces highlight, tap **Finish Scan**, name it, and save.

> The camera-usage string is set via `INFOPLIST_KEY_NSCameraUsageDescription` in build settings — no manual `Info.plist` needed.

## Roadmap

- [ ] Multi-room / whole-floor merging with `RoomBuilder`
- [ ] Export to OBJ and floor-plan PDF
- [ ] iCloud sync of the model library
- [ ] Measurements overlay (wall lengths, ceiling height)

## Why I built this

I wanted to work with Apple's spatial-computing stack on something more real than a toy demo — specifically the RoomPlan → USDZ pipeline and the work of bridging RoomPlan's UIKit capture view cleanly into a SwiftUI app. Roomprint is deliberately small: one job, done end to end, from a live LiDAR sweep to a file you can actually open, share, and drop into other 3D tools.
