// =====================
// 📄 LoginView.swift (Views/Auth)
// =====================
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.appStyle) var appStyle
    
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showPasswordRecovery = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text(TranslationKeys.App.welcomeBack.localized)
                    .font(.custom("Poppins-Bold", size: 24))
                    .foregroundColor(appStyle.textPrimary)
                
                Text(TranslationKeys.Auth.signInToContinue.localized)
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 20)
            
            // Form Fields
            VStack(spacing: 20) {
                // Email Field
                VStack(alignment: .leading, spacing: 8) {
                    Text(TranslationKeys.Auth.email.localized)
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundColor(appStyle.textPrimary)
                    
                    CustomTextField(
                        placeholder: TranslationKeys.Auth.enterEmail.localized,
                        text: $email,
                        keyboard: .emailAddress
                    )
                }
                
                // Password Field
                VStack(alignment: .leading, spacing: 8) {
                    Text(TranslationKeys.Auth.password.localized)
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundColor(appStyle.textPrimary)
                    
                    CustomTextField(
                        placeholder: TranslationKeys.Auth.enterPassword.localized,
                        text: $password,
                        isSecure: !showPassword,
                        trailingIcon: {
                            Button(action: { showPassword.toggle() }) {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundColor(appStyle.textSecondary)
                                    .font(.system(size: 16, weight: .medium))
                            }
                        }
                    )
                }
                
                // Forgot Password
                HStack {
                    Spacer()
                    Button(TranslationKeys.Auth.forgotPassword.localized) {
                        showPasswordRecovery = true
                    }
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundColor(appStyle.accent)
                }
            }
            .padding(.horizontal, 24)
            
            // Error Message
            if !authVM.authError.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(appStyle.error)
                    Text(authVM.authError)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(appStyle.error)
                }
                .padding(.horizontal, 24)
            }
            
            // Login Button
            Button(action: {
                authVM.login(email: email, password: password)
            }) {
                HStack(spacing: 12) {
                    if authVM.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.right")
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    
                    Text(authVM.isLoading ? TranslationKeys.Common.loading.localized : TranslationKeys.Auth.signIn.localized)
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
            .disabled(authVM.isLoading || email.isEmpty || password.isEmpty)
            .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
            .padding(.horizontal, 24)
            
            Spacer()
        }
        .sheet(isPresented: $showPasswordRecovery) {
            PasswordRecoveryView()
                .environmentObject(authVM)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
        .environment(\.appStyle, .light)
}
