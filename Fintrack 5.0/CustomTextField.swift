import SwiftUI

struct CustomTextField<TrailingIcon: View>: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboard: UIKeyboardType = .default
    var trailingIcon: TrailingIcon?
    
    @Environment(\.appStyle) private var appStyle
    
    init(placeholder: String, text: Binding<String>, isSecure: Bool = false, keyboard: UIKeyboardType = .default, @ViewBuilder trailingIcon: () -> TrailingIcon) {
        self.placeholder = placeholder
        self._text = text
        self.isSecure = isSecure
        self.keyboard = keyboard
        self.trailingIcon = trailingIcon()
    }
    
    var body: some View {
        HStack(spacing: 12) {
            if isSecure {
                SecureField(placeholder, text: $text)
                    .textContentType(.password)
                    .keyboardType(keyboard)
            } else {
                TextField(placeholder, text: $text)
                    .textContentType(keyboard == .emailAddress ? .emailAddress : .none)
                    .keyboardType(keyboard)
                    .autocapitalization(keyboard == .emailAddress ? .none : .words)
            }
            
            if let trailingIcon = trailingIcon {
                trailingIcon
            }
        }
        .font(.custom("Poppins-Regular", size: 16))
        .foregroundColor(.primary)
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(appStyle.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(appStyle.textTertiary.opacity(0.3), lineWidth: 1)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(appStyle.accent.opacity(0.3), lineWidth: 1)
                .opacity(text.isEmpty ? 0 : 1)
                .animation(.easeInOut(duration: 0.2), value: text.isEmpty)
        )
    }
}

// Convenience initializer for when no trailing icon is needed
extension CustomTextField where TrailingIcon == EmptyView {
    init(placeholder: String, text: Binding<String>, isSecure: Bool = false, keyboard: UIKeyboardType = .default) {
        self.placeholder = placeholder
        self._text = text
        self.isSecure = isSecure
        self.keyboard = keyboard
        self.trailingIcon = nil
    }
}

#Preview {
    VStack(spacing: 20) {
        CustomTextField(placeholder: "Email", text: .constant(""))
        CustomTextField(placeholder: "Password", text: .constant(""), isSecure: true)
        CustomTextField(placeholder: "With Icon", text: .constant("")) {
            Image(systemName: "eye")
                .foregroundColor(.gray)
        }
    }
    .padding()
    .environment(\.appStyle, .light)
}
