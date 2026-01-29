//
//  ConfettiView.swift
//  FinTrack
//
//  Confetti celebration animation for successful signup
//

import SwiftUI

struct ConfettiView: View {
    @Environment(\.appStyle) var appStyle
    @State private var isAnimating = false
    
    let colors: [Color]
    let particleCount: Int
    
    init(colors: [Color]? = nil, particleCount: Int = 30) {
        self.particleCount = particleCount
        self.colors = colors ?? [
            Color(hex: "#10B981"), // Green
            Color(hex: "#3B82F6"), // Blue
            Color(hex: "#F59E0B"), // Orange
            Color(hex: "#EF4444"), // Red
            Color(hex: "#8B5CF6"), // Purple
            Color(hex: "#EC4899")  // Pink
        ]
    }
    
    var body: some View {
        ZStack {
            ForEach(0..<particleCount, id: \.self) { index in
                ConfettiParticle(
                    color: colors[index % colors.count],
                    index: index,
                    isAnimating: $isAnimating
                )
            }
        }
        .onAppear {
            // Check if reduce motion is enabled
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            
            if !reduceMotion {
                isAnimating = true
            }
        }
        .accessibilityHidden(true)
    }
}

struct ConfettiParticle: View {
    let color: Color
    let index: Int
    @Binding var isAnimating: Bool
    
    @State private var position: CGPoint = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
    @State private var opacity: Double = 1
    @State private var rotation: Double = 0
    @State private var scale: CGFloat = 1
    
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
            .scaleEffect(scale)
            .opacity(opacity)
            .rotationEffect(.degrees(rotation))
            .position(position)
            .onAppear {
                if isAnimating {
                    animateParticle()
                }
            }
            .onChange(of: isAnimating) {
                if isAnimating {
                    animateParticle()
                }
            }
    }
    
    private func animateParticle() {
        // Random angle and distance
        let angle = Double.random(in: 0...360) * .pi / 180
        let distance = CGFloat.random(in: 100...250)
        
        let endX = position.x + cos(angle) * distance
        let endY = position.y + sin(angle) * distance - 50 // Add upward bias
        
        // Stagger the animation based on index
        let delay = Double(index) * 0.02
        
        withAnimation(.easeOut(duration: 1.2).delay(delay)) {
            position = CGPoint(x: endX, y: endY)
            opacity = 0
            rotation = Double.random(in: 0...720)
            scale = CGFloat.random(in: 0.3...1.5)
        }
    }
}

struct SuccessCheckmark: View {
    @Environment(\.appStyle) var appStyle
    @State private var progress: CGFloat = 0
    @State private var scale: CGFloat = 0
    @State private var rotation: Double = -45
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(appStyle.success)
                .frame(width: 100, height: 100)
                .scaleEffect(scale)
            
            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: 50, weight: .bold))
                .foregroundColor(.white)
                .scaleEffect(scale)
                .rotationEffect(.degrees(rotation))
        }
        .onAppear {
            // Check if reduce motion is enabled
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            
            if reduceMotion {
                // No animation for accessibility
                scale = 1.0
                rotation = 0
            } else {
                // Animated entrance with bounce
                withAnimation(.spring(response: 0.6, dampingFraction: 0.6, blendDuration: 0)) {
                    scale = 1.2
                    rotation = 0
                }
                
                // Settle to normal size
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        scale = 1.0
                    }
                }
            }
        }
        .accessibilityLabel("Success")
        .accessibilityAddTraits(.isStaticText)
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.3)
            .ignoresSafeArea()
        
        VStack(spacing: 40) {
            SuccessCheckmark()
            
            ConfettiView()
        }
    }
    .environment(\.appStyle, .light)
}
















