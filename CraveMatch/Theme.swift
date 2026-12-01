// Theme.swift
// Colors and the main button style used across the app.

import SwiftUI

extension Color {
    /// Button background. It stays dark enough for white text in light and dark mode.
    static let craveButton = Color(red: 0.80, green: 0.27, blue: 0.08)

    /// Top of the Home screen's gradient. It fades into the grouped system background.
    static let craveGlow = Color.orange.opacity(0.35)
}

/// A full-width orange button. It turns gray when disabled.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(isEnabled ? Color.white : Color.secondary)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isEnabled ? Color.craveButton : Color(.secondarySystemFill))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
