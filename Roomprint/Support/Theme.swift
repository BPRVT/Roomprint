//
//  Theme.swift
//  Roomprint
//

import SwiftUI

/// Central palette so the app reads as one designed system, not a pile of views.
enum Theme {
    static let accent = Color(red: 0.36, green: 0.42, blue: 0.98)      // indigo
    static let accentSecondary = Color(red: 0.55, green: 0.36, blue: 0.98) // violet

    /// Bold diagonal gradient used for primary actions and the app mark.
    static var brandGradient: LinearGradient {
        LinearGradient(colors: [accent, accentSecondary],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// Soft version of the brand gradient for card and thumbnail backgrounds.
    static var surfaceGradient: LinearGradient {
        LinearGradient(colors: [accent.opacity(0.28), accentSecondary.opacity(0.08)],
                       startPoint: .top, endPoint: .bottom)
    }
}

extension View {
    /// A rounded, gradient-filled "hero" button style used across the app.
    func heroButton() -> some View {
        self
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Theme.accent.opacity(0.35), radius: 12, y: 6)
    }
}
