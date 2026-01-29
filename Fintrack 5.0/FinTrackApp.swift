//
//  FinTrackApp.swift
//  FinTrack
//
//  Created by Agasaro Auca on 26/06/2025.
//

import SwiftUI
#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct FinTrackApp: App {
    // Configure Firebase BEFORE creating the app delegate or any state objects
    private static let firebaseConfiguration: Void = {
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("🔥 Firebase configured at app launch")
        }
        #else
        print("⚠️ Firebase not installed. Add Firebase packages to enable authentication and cloud sync.")
        print("📖 See FIREBASE_PACKAGE_SETUP.md for installation instructions.")
        #endif
    }()
    
    init() {
        _ = Self.firebaseConfiguration
    }

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @StateObject var userManager = UserManager()
    @StateObject var transactionVM = TransactionViewModel()
    @StateObject var authVM = AuthViewModel()
    @StateObject var onboardingManager = OnboardingManager()
    @StateObject var notificationService = NotificationService.shared
    @StateObject var notificationCenterVM = NotificationCenterViewModel()
    @StateObject var languageManager = LanguageManager.shared
    @StateObject var currencyManager = CurrencyManager.shared
    
    // Determine if onboarding should be shown
    var shouldShowOnboarding: Bool {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        // Show onboarding only if not completed AND user is not logged in
        return !hasCompletedOnboarding && !authVM.isLoggedIn
    }

    var body: some Scene {
        WindowGroup {
            AppStyleRoot(authVM: authVM) {
                Group {
                    if shouldShowOnboarding {
                        OnboardingFlowView()
                    } else {
                        ContentView()
                    }
                }
                .environmentObject(userManager)
                .environmentObject(transactionVM)
                .environmentObject(authVM)
                .environmentObject(onboardingManager)
                .environmentObject(notificationService)
                .environmentObject(notificationCenterVM)
                .environmentObject(languageManager)
                .environmentObject(currencyManager)
            }
            .onAppear {
                // Start observing auth state now that Firebase is ready
                authVM.observeAuthState()
                let householdId = UserDefaults.standard.string(forKey: "currentHouseholdId")
                transactionVM.updateHouseholdContext(householdId: householdId)
                notificationCenterVM.updateHouseholdContext(householdId: householdId)
                
                // Skip onboarding if user has valid session
                let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
                if hasCompletedOnboarding || authVM.isLoggedIn {
                    onboardingManager.currentStep = .complete
                }
                
                // Check for weekly summary notifications
                if authVM.isLoggedIn {
                    transactionVM.checkWeeklySummary()
                }
            }
            .onChange(of: authVM.session?.uid) {
                let householdId = UserDefaults.standard.string(forKey: "currentHouseholdId")
                transactionVM.updateHouseholdContext(householdId: householdId)
                notificationCenterVM.updateHouseholdContext(householdId: householdId)
            }
        }
    }
}

private struct AppStyleRoot<Content: View>: View {
    @ObservedObject var authVM: AuthViewModel
    let content: Content

    init(authVM: AuthViewModel, @ViewBuilder content: () -> Content) {
        self.authVM = authVM
        self.content = content()
    }

    var body: some View {
        content
            .environment(\.appStyle, authVM.prefersDarkMode ? .dark : .light)
            .preferredColorScheme(authVM.prefersDarkMode ? .dark : .light)
    }
}
