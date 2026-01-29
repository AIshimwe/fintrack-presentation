//
//  AnimatedFormField.swift
//  FinTrack
//
//  Animated form field with floating placeholder and staggered entrance
//

import SwiftUI

struct AnimatedFormField: View {
    @Environment(\.appStyle) var appStyle
    @Binding var text: String
    @Binding var isSecure: Bool
    
    let label: String
    let placeholder: String
    let keyboard: UIKeyboardType
    let isPassword: Bool
    let delay: Double
    let trailingIcon: (() -> AnyView)?
    
    @State private var offset: CGFloat = 20
    @State private var opacity: Double = 0
    @FocusState private var isFocused: Bool
    
    init(
        label: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default,
        isPassword: Bool = false,
        isSecure: Binding<Bool> = .constant(true),
        delay: Double = 0,
        trailingIcon: (() -> AnyView)? = nil
    ) {
        self.label = label
        self.placeholder = placeholder
        self._text = text
        self.keyboard = keyboard
        self.isPassword = isPassword
        self._isSecure = isSecure
        self.delay = delay
        self.trailingIcon = trailingIcon
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Floating label
            Text(label)
                .font(.custom("Poppins-SemiBold", size: isFocused || !text.isEmpty ? 12 : 14))
                .foregroundColor(isFocused ? appStyle.primary : appStyle.textSecondary)
                .offset(y: isFocused || !text.isEmpty ? 0 : 8)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isFocused)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: text.isEmpty)
                .accessibilityHidden(true)
            
            HStack(spacing: 12) {
                if isPassword && isSecure {
                    SecureField(placeholder, text: $text)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                        .keyboardType(keyboard)
                        .focused($isFocused)
                        .accessibilityLabel(label)
                        .accessibilityValue(text.isEmpty ? "empty" : "filled")
                } else {
                    TextField(placeholder, text: $text)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(keyboard == .emailAddress ? .never : .sentences)
                        .autocorrectionDisabled(keyboard == .emailAddress)
                        .focused($isFocused)
                        .accessibilityLabel(label)
                        .accessibilityValue(text.isEmpty ? "empty" : "filled")
                }
                
                if let icon = trailingIcon {
                    icon()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(appStyle.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isFocused ? appStyle.primary : appStyle.textTertiary.opacity(0.3),
                                lineWidth: isFocused ? 2 : 1
                            )
                    )
                    .shadow(
                        color: isFocused ? appStyle.primary.opacity(0.1) : .clear,
                        radius: 8,
                        x: 0,
                        y: 4
                    )
            )
        }
        .offset(y: offset)
        .opacity(opacity)
        .onAppear {
            // Check if reduce motion is enabled
            let reduceMotion = UIAccessibility.isReduceMotionEnabled
            
            if reduceMotion {
                // No animation for accessibility
                offset = 0
                opacity = 1.0
            } else {
                // Staggered slide-up animation
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(delay)) {
                    offset = 0
                    opacity = 1.0
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        AnimatedFormField(
            label: "Email",
            placeholder: "Enter your email",
            text: .constant(""),
            keyboard: .emailAddress,
            delay: 0
        )
        
        AnimatedFormField(
            label: "Password",
            placeholder: "Enter your password",
            text: .constant(""),
            isPassword: true,
            delay: 0.1
        )
    }
    .padding()
    .environment(\.appStyle, .light)
}
















