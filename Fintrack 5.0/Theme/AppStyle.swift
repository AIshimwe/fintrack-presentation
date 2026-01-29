//
//  AppStyle.swift
//  FinTrack
//
//  Created by Agasaro Auca on 21/08/2025.
//

//
//  AppStyle.swift
//  FinTrack
//

import SwiftUI

private struct AppStyleKey: EnvironmentKey {
    static let defaultValue: AppTheme = .light
}

extension EnvironmentValues {
    var appStyle: AppTheme {
        get { self[AppStyleKey.self] }
        set { self[AppStyleKey.self] = newValue }
    }
}

// MARK: - Design System Helpers

struct CardContainer: ViewModifier {
    @Environment(\.appStyle) private var appStyle
    func body(content: Content) -> some View {
        content
            .padding()
            .background(appStyle.cardBackground)
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func cardContainer() -> some View {
        modifier(CardContainer())
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct FilledAccentButtonStyle: ButtonStyle {
    @Environment(\.appStyle) private var appStyle
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(appStyle.accent.opacity(configuration.isPressed ? 0.85 : 1))
            .cornerRadius(12)
            .shadow(color: appStyle.accent.opacity(0.25), radius: 6, x: 0, y: 3)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Activates the primary action")
            .onChange(of: configuration.isPressed) {
                #if os(iOS)
                if configuration.isPressed {
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }
                #endif
            }
    }
}
