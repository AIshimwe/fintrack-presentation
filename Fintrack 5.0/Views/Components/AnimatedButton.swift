//
//  AnimatedButton.swift
//  FinTrack
//
//  Animated button with 3D scale effect and haptic feedback
//

import SwiftUI

struct AnimatedButton: View {
    @Environment(\.appStyle) var appStyle
    
    let title: String
    let icon: String
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var offset: CGFloat = 20
    @State private var opacity: Double = 0
    
    var body: some View {
        Button(action: {
            // Haptic feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            action()
        }) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                
                Text(isLoading ? "Processing..." : title)
                    .font(.custom("Poppins-SemiBold", size: 16))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                appStyle.accent,
                                appStyle.primary
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .shadow(
                color: appStyle.accent.opacity(isPressed ? 0.2 : 0.4),
                radius: isPressed ? 4 : 12,
                x: 0,
                y: isPressed ? 2 : 6
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .opacity(isDisabled ? 0.6 : 1.0)
        }
        .disabled(isDisabled || isLoading)
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed && !isDisabled {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            isPressed = true
                        }
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
        )
        .offset(y: offset)
        .opacity(opacity)
        .accessibilityLabel(title)
        .accessibilityHint(isDisabled ? "Button is disabled" : "Double tap to \(title.lowercased())")
        .accessibilityAddTraits(isDisabled ? [.isButton, .isStaticText] : .isButton)
        .onAppear {
            // Check if reduce motion is enabled
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            
            if reduceMotion {
                // No animation for accessibility
                offset = 0
                opacity = 1.0
            } else {
                // Slide-up animation
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2)) {
                    offset = 0
                    opacity = 1.0
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        AnimatedButton(
            title: "Sign Up",
            icon: "person.badge.plus",
            isLoading: false,
            isDisabled: false,
            action: { print("Tapped") }
        )
        
        AnimatedButton(
            title: "Sign Up",
            icon: "person.badge.plus",
            isLoading: true,
            isDisabled: false,
            action: { print("Tapped") }
        )
        
        AnimatedButton(
            title: "Sign Up",
            icon: "person.badge.plus",
            isLoading: false,
            isDisabled: true,
            action: { print("Tapped") }
        )
    }
    .padding()
    .environment(\.appStyle, .light)
}
















