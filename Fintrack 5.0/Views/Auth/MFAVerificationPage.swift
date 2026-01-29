//
//  MFAVerificationPage.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import SwiftUI
import Combine
import UIKit
import CoreImage

struct MFAVerificationPage: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @Environment(\.appStyle) var appStyle
    
    let mode: MFAMode
    let isPasswordReset: Bool
    let onVerificationSuccess: () -> Void
    
    @State private var otp = ""
    @State private var otpDigits: [String] = Array(repeating: "", count: 6)
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var timeRemaining: Int = 300 // 5 minutes
    @State private var canResend = false
    @State private var isPasswordResetMode = false
    @FocusState private var focusedField: Int?
    @State private var lastInputTime: Date = Date()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 8) {
                            Image(systemName: isPasswordReset ? "key.fill" : "lock.shield")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 64, height: 64)
                                .foregroundColor(appStyle.accent)
                            
                            Text(isPasswordReset ? "Reset Your Password" : "Verify Your Identity")
                                .font(.custom("Poppins-Bold", size: 24))
                                .foregroundColor(appStyle.textPrimary)
                            
                            Text(instructionText)
                                .font(.custom("Poppins-Medium", size: 16))
                                .foregroundColor(appStyle.textSecondary)
                                .multilineTextAlignment(.center)
                            if !isPasswordReset {
                                Text(emailDisplay)
                                    .font(.custom("Poppins-SemiBold", size: 16))
                                    .foregroundColor(appStyle.textPrimary)
                            }
                        }
                        
                        if isPasswordResetMode {
                            // Password Reset Section
                            VStack(spacing: 20) {
                                VStack(spacing: 16) {
                                    Text("Set New Password")
                                        .font(.custom("Poppins-SemiBold", size: 18))
                                        .foregroundColor(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    VStack(spacing: 12) {
                                        Text("New Password")
                                            .font(.custom("Poppins-Medium", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        
                                        CustomTextField(
                                            placeholder: "Enter new password",
                                            text: $newPassword,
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
                                    
                                    VStack(spacing: 12) {
                                        Text("Confirm Password")
                                            .font(.custom("Poppins-Medium", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        
                                        CustomTextField(
                                            placeholder: "Confirm new password",
                                            text: $confirmPassword,
                                            isSecure: !showConfirmPassword,
                                            trailingIcon: {
                                                Button(action: { showConfirmPassword.toggle() }) {
                                                    Image(systemName: showConfirmPassword ? "eye.slash" : "eye")
                                                        .foregroundColor(appStyle.textSecondary)
                                                        .font(.system(size: 16, weight: .medium))
                                                }
                                            }
                                        )
                                    }
                                    
                                    if !errorMessage.isEmpty {
                                        HStack {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                                .foregroundColor(appStyle.error)
                                            Text(errorMessage)
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundColor(appStyle.error)
                                        }
                                    }
                                    
                                    Button(action: resetPassword) {
                                        HStack(spacing: 12) {
                                            if isLoading {
                                                ProgressView()
                                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                                    .scaleEffect(0.8)
                                            } else {
                                                Image(systemName: "key.fill")
                                                    .font(.title3)
                                                    .fontWeight(.semibold)
                                            }
                                            
                                            Text(isLoading ? "Resetting..." : "Reset Password")
                                                .font(.custom("Poppins-SemiBold", size: 16))
                                        }
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 18)
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(canResetPassword ? appStyle.accent : appStyle.textTertiary)
                                        )
                                        .shadow(color: canResetPassword ? appStyle.accent.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                                    }
                                    .disabled(!canResetPassword || isLoading)
                                    .opacity(canResetPassword ? 1.0 : 0.6)
                                }
                                .padding()
                                .background(appStyle.cardBackground)
                                .cornerRadius(16)
                                .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                            }
                        }
                        
                        // No email resent UI; TOTP-only flow
                        if !isPasswordResetMode {
                            VStack(spacing: 16) {
                                HStack(spacing: 12) {
                                    ForEach(0..<6, id: \.self) { index in
                                        TextField("", text: Binding(
                                            get: { otpDigits[index] },
                                            set: { newValue in if newValue != otpDigits[index] { handleOTPInput(index: index, newValue: newValue) } }
                                        ))
                                        .keyboardType(.numberPad)
                                        .multilineTextAlignment(.center)
                                        .frame(width: 50, height: 60)
                                        .background(appStyle.surface)
                                        .cornerRadius(12)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(appStyle.accent, lineWidth: 2)
                                        )
                                        .font(.custom("Poppins-Bold", size: 24))
                                        .foregroundColor(.primary)
                                        .focused($focusedField, equals: index)
                                    }
                                }
                                
                                if !errorMessage.isEmpty {
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .foregroundColor(appStyle.error)
                                        Text(errorMessage)
                                            .font(.custom("Poppins-Medium", size: 14))
                                            .foregroundColor(appStyle.error)
                                    }
                                }
                                
                                Button(action: verifyOTP) {
                                    HStack(spacing: 12) {
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                                .scaleEffect(0.8)
                                        } else {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.title3)
                                                .fontWeight(.semibold)
                                        }
                                        
                                        Text(isLoading ? "Verifying..." : "Verify Code")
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
                                .disabled(otp.count != 6 || isLoading)
                                .opacity((otp.count != 6) ? 0.6 : 1.0)
                                
                                if isEmailMode {
                                    HStack(spacing: 8) {
                                        Image(systemName: "clock")
                                            .foregroundColor(appStyle.textSecondary)
                                        Text(canResend ? "You can request a new code." : "Resend available in \(timeRemaining) seconds.")
                                            .font(.custom("Poppins-Regular", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                        Spacer()
                                        Button("Resend Code", action: resendOTP)
                                            .font(.custom("Poppins-SemiBold", size: 14))
                                            .foregroundColor(canResend ? appStyle.accent : appStyle.textTertiary)
                                            .disabled(!canResend || isLoading)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle(isPasswordReset ? "Reset Password" : "Verify Code")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading:
                Button("Cancel") {
                    authVM.cancelPendingMFA()
                    dismiss()
                }
                .font(.custom("Poppins-Medium", size: 16))
                .foregroundColor(appStyle.textSecondary)
            )
        }
        .onReceive(timer) { _ in
            guard isEmailMode else { return }
            if timeRemaining > 0 {
                timeRemaining -= 1
                if timeRemaining == 0 {
                    canResend = true
                }
            }
        }
        .onAppear {
            if !isPasswordResetMode {
                focusedField = 0
            }
            otpDigits = Array(repeating: "", count: 6)
            otp = ""
            timeRemaining = isEmailMode ? 300 : 0
            canResend = !isEmailMode
        }
    }
    
    private func handleOTPInput(index: Int, newValue: String) {
        print("🔐 OTP Input - Index: \(index), NewValue: '\(newValue)', Current: '\(otpDigits[index])'")
        print("🔐 OTP Input - All digits: \(otpDigits)")
        
        // Only allow single character input
        guard newValue.count <= 1 else { 
            print("🔐 OTP Input - Rejected: More than 1 character")
            return 
        }
        
        if newValue.isEmpty {
            // Handle deletion (backspace)
            print("🔐 OTP Input - Handling deletion")
            if !otpDigits[index].isEmpty {
                // Clear current field
                print("🔐 OTP Input - Clearing current field \(index)")
                otpDigits[index] = ""
            } else if index > 0 {
                // If current field is empty, move to previous field and clear it
                print("🔐 OTP Input - Moving to previous field \(index - 1)")
                otpDigits[index - 1] = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    focusedField = index - 1
                }
            }
        } else {
            // Handle digit input - only accept numbers
            let digit = newValue.last ?? Character("")
            print("🔐 OTP Input - Handling digit: \(digit), isNumber: \(digit.isNumber)")
            if digit.isNumber {
                // Set the new digit
                print("🔐 OTP Input - Setting digit \(digit) at index \(index)")
                otpDigits[index] = String(digit)
                
                // Auto-advance to next field
                if index < 5 {
                    print("🔐 OTP Input - Auto-advancing to field \(index + 1)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        focusedField = index + 1
                    }
                }
            }
        }
        
        // Update the combined OTP string
        let newOtp = otpDigits.joined()
        print("🔐 OTP Input - New OTP: '\(newOtp)'")
        otp = newOtp
    }
    
    // MARK: - Computed Properties
    private var canResetPassword: Bool {
        !newPassword.isEmpty && 
        !confirmPassword.isEmpty && 
        newPassword.count >= 6 && 
        newPassword == confirmPassword
    }
    
    // MARK: - Methods
    private func verifyOTP() {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = ""
        
        Task {
            let success = await authVM.verifyOTP(code: otp, isPasswordReset: isPasswordReset)
            await MainActor.run {
                if success {
                    if isPasswordReset {
                        // Switch to password reset mode - don't call onVerificationSuccess yet
                        isPasswordResetMode = true
                        print("🔐 MFA: OTP verified, switching to password reset mode")
                    } else {
                        onVerificationSuccess()
                    }
                } else {
                    errorMessage = "Invalid or expired code. Please try again."
                }
                isLoading = false
            }
        }
    }

    private func resetPassword() {
        guard canResetPassword else {
            print("🔐 MFA: Cannot reset password - validation failed")
            return
        }
        print("🔐 MFA: Password reset via MFA page is disabled; use email reset flow")
        isLoading = true
        errorMessage = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.isLoading = false
            self.errorMessage = "Use Forgot Password to reset via email."
        }
    }
    
    private func resendOTP() {
        guard isEmailMode else { return }
        isLoading = true
        errorMessage = ""
        
        authVM.resendOTP(email: emailDisplay)
        timeRemaining = 300
        canResend = false
        otp = ""
        otpDigits = Array(repeating: "", count: 6)
        focusedField = 0
        
        isLoading = false
    }
    private var instructionText: String {
        if isPasswordReset {
            return "Enter the verification code and set your new password"
        }
        return isEmailMode ? "Enter the 6-digit code sent to your email to continue." : "Enter the 6-digit code from your authenticator app to continue."
    }
    
    private var emailDisplay: String {
        switch mode {
        case .email(let email), .totp(let email):
            return email
        }
    }
    
    private var isEmailMode: Bool {
        if case .email = mode { return true }
        return false
    }
}

#Preview {
    MFAVerificationPage(mode: .email(email: "test@example.com"), isPasswordReset: false) {
        print("Verification successful")
    }
    .environmentObject(AuthViewModel())
}
