


import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var authVM: AuthViewModel
    
    var body: some View {
        Group {
            if authVM.isLoggedIn {
                AdaptiveRootView()
            } else {
                AuthPage()
            }
        }
        .sheet(isPresented: $authVM.showMFAVerification) {
            if let mode = authVM.pendingMFAMode {
                MFAVerificationPage(mode: mode, isPasswordReset: false) {
                    // On success, AuthViewModel.verifyOTP already sets isLoggedIn and hides sheet
                }
                .environmentObject(authVM)
            } else {
                EmptyView()
            }
        }
#if canImport(FirebaseAuth)
        .sheet(isPresented: $authVM.showFirebaseMFA) {
            FirebaseMFAVerificationView()
                .environmentObject(authVM)
        }
#endif
    }
}

#Preview {
    ContentView()
        .environmentObject(UserManager())
        .environmentObject(AuthViewModel())
        .environment(\.appStyle, .light)
}

