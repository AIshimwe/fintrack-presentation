//
//  AnimatedLogo.swift
//  FinTrack
//
//  Animated logo with pulse/scale effect
//

import SwiftUI

struct AnimatedLogo: View {
    @Environment(\.appStyle) var appStyle
    @State private var scale: CGFloat = 0.9
    @State private var opacity: Double = 0
    @AccessibilityFocusState private var isFocused: Bool
    
    var body: some View {
        ZStack {
            // Background gradient circle
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            appStyle.primary.opacity(0.2),
                            appStyle.accent.opacity(0.1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 120, height: 120)
                .scaleEffect(scale)
            
            // Icon
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 50, weight: .semibold))
                .foregroundColor(appStyle.primary)
                .scaleEffect(scale)
        }
        .opacity(opacity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("FinTrack logo")
        .accessibilityAddTraits(.isImage)
        .accessibilityFocused($isFocused)
        .onAppear {
            // Check if reduce motion is enabled
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            
            if reduceMotion {
                // No animation for accessibility
                scale = 1.0
                opacity = 1.0
            } else {
                // Animated entrance
                withAnimation(.easeOut(duration: 0.6)) {
                    opacity = 1.0
                }
                
                withAnimation(
                    .easeInOut(duration: 0.9)
                    .repeatCount(1, autoreverses: true)
                ) {
                    scale = 1.05
                }
                
                // Return to normal scale
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        scale = 1.0
                    }
                }
            }
        }
    }
}

#Preview {
    AnimatedLogo()
        .environment(\.appStyle, .light)
}
















