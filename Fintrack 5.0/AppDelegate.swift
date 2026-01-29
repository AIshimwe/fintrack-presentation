//
//  AppDelegate.swift
//  FinTrack
//
//  Handles Firebase Phone Auth notification forwarding
//

import UIKit
#if canImport(FirebaseCore)
import FirebaseCore
#endif
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Firebase is already configured statically in FinTrackApp
        // Register for remote notifications for Phone Auth
        #if targetEnvironment(macCatalyst)
        return true
        #endif
        application.registerForRemoteNotifications()
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        #if canImport(FirebaseAuth)
        #if targetEnvironment(macCatalyst)
        return
        #endif
        #if targetEnvironment(simulator)
        // APNs token is not available on simulator; skip to avoid FirebaseAuth crash.
        return
        #endif
        guard !deviceToken.isEmpty else {
            print("⚠️ AppDelegate: Empty APNs token, skipping Firebase Auth registration")
            return
        }
        // Ensure Firebase is configured before setting APNS token
        guard FirebaseApp.app() != nil else {
            print("⚠️ AppDelegate: Firebase not configured yet, skipping APNS token registration")
            return
        }
        
        // Forward APNs token to Firebase Auth for Phone Auth
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        print("🔐 AppDelegate: APNs token registered with Firebase Auth")
        #endif
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("🔐 AppDelegate: Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        #if canImport(FirebaseAuth)
        // Forward notification to Firebase Auth
        if Auth.auth().canHandleNotification(userInfo) {
            print("🔐 AppDelegate: Notification handled by Firebase Auth")
            completionHandler(.noData)
            return
        }
        #endif
        completionHandler(.noData)
    }
}
