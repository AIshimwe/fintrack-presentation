import SwiftUI
#if canImport(FirebaseAuth)
import FirebaseAuth

struct FirebaseMFAVerificationView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appStyle) var appStyle
    
    @State private var code: String = ""
    @State private var requestedInitialCode = false
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    if let state = authVM.firebaseMFAState {
                        VStack(spacing: 8) {
                            Text("Two-Step Verification")
                                .font(.custom("Poppins-Bold", size: 22))
                                .foregroundColor(appStyle.textPrimary)
                            
                            Text("Enter the code we just sent to your trusted number to finish signing in.")
                                .font(.custom("Poppins-Regular", size: 15))
                                .foregroundColor(appStyle.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 8)
                        
                        if state.hints.count > 1 {
                            Picker("Verification method", selection: Binding<Int>(
                                get: { state.selectedHintIndex },
                                set: { authVM.updateFirebaseSelectedHint(index: $0) }
                            )) {
                                ForEach(Array(state.hints.enumerated()), id: \.offset) { index, hint in
                                    Text(displayName(for: hint))
                                        .tag(index)
                                }
                            }
                            .pickerStyle(.segmented)
                        } else if let hint = state.selectedHint {
                            HStack {
                                Image(systemName: "phone.fill")
                                    .foregroundColor(appStyle.accent)
                                Text(displayName(for: hint))
                                    .font(.custom("Poppins-Medium", size: 16))
                                    .foregroundColor(appStyle.textPrimary)
                                Spacer()
                            }
                            .padding()
                            .background(appStyle.cardBackground)
                            .cornerRadius(12)
                        }
                        
                        Button(action: authVM.sendFirebaseMFACode) {
                            HStack(spacing: 12) {
                                if authVM.isSendingFirebaseCode {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "message.fill")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                }
                                Text(authVM.isSendingFirebaseCode ? "Sending..." : "Send Code")
                                    .font(.custom("Poppins-SemiBold", size: 16))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(appStyle.accent)
                            )
                            .shadow(color: appStyle.accent.opacity(0.25), radius: 8, x: 0, y: 4)
                        }
                        .disabled(authVM.isSendingFirebaseCode)
                        .opacity(authVM.isSendingFirebaseCode ? 0.7 : 1.0)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Verification Code")
                                .font(.custom("Poppins-SemiBold", size: 15))
                                .foregroundColor(appStyle.textPrimary)
                            
                            CustomTextField(
                                placeholder: "6-digit code",
                                text: $code,
                                keyboard: .numberPad
                            )
                        }
                        
                        if !authVM.firebaseMFAError.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(appStyle.error)
                                Text(authVM.firebaseMFAError)
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundColor(appStyle.error)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        Button(action: { authVM.completeFirebaseSignIn(with: code) }) {
                            HStack(spacing: 12) {
                                if authVM.isVerifyingFirebaseCode {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                }
                                
                                Text(authVM.isVerifyingFirebaseCode ? "Verifying..." : "Verify & Continue")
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
                        .disabled(code.count < 6 || authVM.isVerifyingFirebaseCode)
                        .opacity(code.count < 6 ? 0.6 : 1.0)
                        
                        Spacer()
                    } else {
                        VStack(spacing: 16) {
                            ProgressView()
                            Text("Preparing multi-factor challenge...")
                                .font(.custom("Poppins-Medium", size: 16))
                                .foregroundColor(appStyle.textSecondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Verify Identity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        authVM.cancelFirebaseMFA()
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        .onAppear {
            print("🔐 FirebaseMFAVerificationView: onAppear called")
            print("🔐 FirebaseMFAVerificationView: requestedInitialCode = \(requestedInitialCode)")
            guard !requestedInitialCode else {
                print("🔐 FirebaseMFAVerificationView: Already requested initial code, skipping")
                return
            }
            requestedInitialCode = true
            print("🔐 FirebaseMFAVerificationView: Calling sendFirebaseMFACode()")
            authVM.sendFirebaseMFACode()
        }
    }
    
    private func displayName(for hint: MultiFactorInfo) -> String {
        if let phoneInfo = hint as? PhoneMultiFactorInfo {
            return phoneInfo.phoneNumber
        }
        return hint.displayName ?? "Second factor"
    }
}
#endif

