//
//  NotificationCenterViewModel.swift
//  FinTrack
//
//  Manages in-app notifications from Firestore.
//

import Foundation
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

@MainActor
final class NotificationCenterViewModel: ObservableObject {
    @Published private(set) var notifications: [AppNotification] = []
    @Published var isPresented: Bool = false
    
    private let firestoreService = FirestoreService.shared
    private var currentHouseholdId: String?
    private var notificationsListener: ListenerRegistration?
    private var authUserObserver: NSObjectProtocol?
    
    var unreadCount: Int {
        notifications.filter { $0.readAt == nil }.count
    }

    init() {
        authUserObserver = NotificationCenter.default.addObserver(
            forName: .authUserDidChange,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let householdId = notification.userInfo?["householdId"] as? String
            self?.updateHouseholdContext(householdId: householdId)
        }
    }

    deinit {
        if let observer = authUserObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    func updateHouseholdContext(householdId: String?) {
        guard currentHouseholdId != householdId else { return }
        currentHouseholdId = householdId
        #if canImport(FirebaseFirestore)
        firestoreService.removeListener(notificationsListener)
        notificationsListener = nil
        #endif
        notifications = []
        
        guard let householdId, !householdId.isEmpty else { return }
        #if canImport(FirebaseFirestore)
        notificationsListener = firestoreService.listenToNotifications(householdId: householdId) { [weak self] notifications in
            self?.notifications = notifications
        }
        #endif
    }
    
    func markRead(_ notification: AppNotification) {
        guard notification.readAt == nil, let householdId = currentHouseholdId else { return }
        Task {
            try? await firestoreService.markNotificationRead(householdId: householdId, notificationId: notification.id)
        }
    }
    
    func markAllRead() {
        guard let householdId = currentHouseholdId else { return }
        let unread = notifications.filter { $0.readAt == nil }
        Task {
            for notification in unread {
                try? await firestoreService.markNotificationRead(householdId: householdId, notificationId: notification.id)
            }
        }
    }
}

