import SwiftUI

struct PasswordRecoveryView: View {
    @State private var email = ""
    @State private var message = ""
    @State private var isLoading = false
    @State private var showMFAVerification = false
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appStyle) var appStyle

    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Password Recovery")
                        .font(.custom("Poppins-Bold", size: 24))
                        .foregroundColor(appStyle.textPrimary)

                    Text("Enter your email to verify with your authenticator app and reset your password.")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    CustomTextField(placeholder: "Enter your email", text: $email, keyboard: .emailAddress, trailingIcon: { EmptyView() })

                    if !message.isEmpty {
                        Text(message)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(message.contains("error") || message.contains("No account") ? appStyle.error : appStyle.accent)
                    }

                    Button(action: recoverPassword) {
                        HStack(spacing: 12) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "arrow.right")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }
                            
                            Text(isLoading ? "Processing..." : "Verify with Authenticator")
                                .font(.custom("Poppins-SemiBold", size: 16))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(appStyle.accent)
                        )
                        .shadow(color: appStyle.accent.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isLoading || email.isEmpty)
                    .opacity((email.isEmpty) ? 0.6 : 1.0)

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Recover Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        // Legacy MFA sheet removed; Firebase password reset is email-based
    }
    
    private func recoverPassword() {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            message = "Please enter your email address"
            return
        }
        
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        isLoading = true
        message = ""

        FirebaseAuthManager.shared.sendPasswordReset(email: normalizedEmail) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success:
                    self.message = "Password reset email sent. Check your inbox."
                case .failure(let error):
                    self.message = error.localizedDescription
                }
            }
        }
    }
}
