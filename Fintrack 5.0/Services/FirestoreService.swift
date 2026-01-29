//
//  FirestoreService.swift
//  FinTrack
//
//  Firestore integration service for transactions, budgets, and user profiles
//  This serves as the single source of truth for all app data
//
//  NOTE: Add Firebase packages to Xcode to enable this service.
//  See FIREBASE_PACKAGE_SETUP.md for instructions.
//

import Foundation
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif
import Combine

// MARK: - Firestore Document Models

#if canImport(FirebaseFirestore)

struct FirestoreTransaction: Codable {
    let id: String?
    let amount: Double
    let type: String // "income" or "expense"
    let category: String
    let timestamp: Timestamp
    let notes: String
    let currency: String
    let monthKey: String
    let ownerUid: String
    let createdAt: Timestamp
    let updatedAt: Timestamp?
    
    // Convert to app Transaction model
    func toTransaction(documentId: String) -> Transaction {
        let resolvedId = id ?? documentId
        return Transaction(
            id: UUID(uuidString: resolvedId) ?? UUID(),
            type: type == "income" ? .income : .expense,
            amount: amount,
            category: category,
            date: timestamp.dateValue(),
            notes: notes
        )
    }
}

struct FirestoreBudget: Codable {
    let id: String
    let amount: Double
    let category: String?
    let period: String // "monthly" or "yearly"
    let startDate: Timestamp
    let endDate: Timestamp?
    let createdAt: Timestamp
    let updatedAt: Timestamp?
}

struct FirestoreUserProfile: Codable {
    let uid: String?
    let email: String
    let displayName: String
    let preferredCurrency: String
    let locale: String
    let notificationsEnabled: Bool
    let defaultHouseholdId: String?
    let createdAt: Timestamp
    let updatedAt: Timestamp?
}

struct FirestoreHousehold: Codable {
    let id: String?
    let name: String
    let ownerUid: String
    let createdAt: Timestamp?
    let updatedAt: Timestamp?
}

struct FirestoreHouseholdMember: Codable {
    let uid: String
    let role: String
    let joinedAt: Timestamp?
}

struct FirestoreNotification: Codable {
    let id: String?
    let title: String
    let body: String
    let type: String
    let severity: String
    let createdAt: Timestamp?
    let readAt: Timestamp?
    let metadata: [String: String]?
    
    func toAppNotification(documentId: String) -> AppNotification? {
        let resolvedId = id ?? documentId
        guard let type = AppNotificationType(rawValue: type),
              let severity = AppNotificationSeverity(rawValue: severity) else {
            return nil
        }
        let created = createdAt?.dateValue() ?? Date()
        let read = readAt?.dateValue()
        return AppNotification(
            id: resolvedId,
            title: title,
            body: body,
            type: type,
            severity: severity,
            createdAt: created,
            readAt: read,
            metadata: metadata
        )
    }
}

// MARK: - Firestore Service

@MainActor
class FirestoreService: ObservableObject {
    static let shared = FirestoreService()
    
    private let db = Firestore.firestore()
    private var listeners: [ListenerRegistration] = []
    
    @Published var syncStatus: SyncStatus = .idle
    
    enum SyncStatus {
        case idle
        case syncing
        case synced
        case error(String)
    }
    
    private init() {
        configureFirestore()
    }
    
    private func configureFirestore() {
        // Enable offline persistence
        let settings = FirestoreSettings()
        settings.isPersistenceEnabled = true
        settings.cacheSizeBytes = FirestoreCacheSizeUnlimited
        db.settings = settings
    }

    private func monthKey(for date: Date) -> String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 1
        return String(format: "%04d-%02d", year, month)
    }

    private func monthRange(for date: Date) -> (start: Date, end: Date)? {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: date) else {
            return nil
        }
        return (interval.start, interval.end)
    }
    
    // MARK: - User Profile
    
    func createUserProfile(uid: String, email: String, displayName: String, currency: String = "USD", defaultHouseholdId: String? = nil) async throws {
        let profile = FirestoreUserProfile(
            uid: uid,
            email: email,
            displayName: displayName,
            preferredCurrency: currency,
            locale: Locale.current.identifier,
            notificationsEnabled: true,
            defaultHouseholdId: defaultHouseholdId,
            createdAt: Timestamp(),
            updatedAt: nil
        )
        
        try await db.collection("users").document(uid).setData([
            "uid": uid,
            "email": profile.email,
            "displayName": profile.displayName,
            "preferredCurrency": profile.preferredCurrency,
            "locale": profile.locale,
            "notificationsEnabled": profile.notificationsEnabled,
            "defaultHouseholdId": profile.defaultHouseholdId as Any,
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ])
    }
    
    func getUserProfile(uid: String) async throws -> FirestoreUserProfile? {
        let doc = try await db.collection("users").document(uid).getDocument()
        return try? doc.data(as: FirestoreUserProfile.self)
    }
    
    func updateUserProfile(uid: String, updates: [String: Any]) async throws {
        var data = updates
        data["updatedAt"] = FieldValue.serverTimestamp()
        try await db.collection("users").document(uid).updateData(data)
    }

    // MARK: - Households

    func createHousehold(ownerUid: String, name: String) async throws -> String {
        let householdRef = db.collection("households").document()
        let data: [String: Any] = [
            "name": name,
            "ownerUid": ownerUid,
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        try await householdRef.setData(data)
        return householdRef.documentID
    }

    func addHouseholdMember(householdId: String, uid: String, role: String) async throws {
        let member: [String: Any] = [
            "uid": uid,
            "role": role,
            "joinedAt": FieldValue.serverTimestamp()
        ]
        try await db.collection("households").document(householdId)
            .collection("members").document(uid)
            .setData(member)
    }

    func getHouseholdById(_ householdId: String) async throws -> FirestoreHousehold? {
        let doc = try await db.collection("households").document(householdId).getDocument()
        return try? doc.data(as: FirestoreHousehold.self)
    }

    func getHouseholdMemberRole(householdId: String, uid: String) async throws -> String? {
        let doc = try await db.collection("households").document(householdId)
            .collection("members").document(uid)
            .getDocument()
        return doc.data()?["role"] as? String
    }

    func ensureHouseholdMembership(householdId: String, uid: String) async throws -> String {
        if let role = try await getHouseholdMemberRole(householdId: householdId, uid: uid) {
            return role
        }
        let householdDoc = try await db.collection("households").document(householdId).getDocument()
        let ownerUid = householdDoc.data()?["ownerUid"] as? String
        let role = ownerUid == uid ? "admin" : "member"
        try await addHouseholdMember(householdId: householdId, uid: uid, role: role)
        return role
    }

    func getUserDefaultHouseholdId(uid: String) async throws -> String? {
        let doc = try await db.collection("users").document(uid).getDocument()
        return doc.data()?["defaultHouseholdId"] as? String
    }

    func ensureHouseholdForUser(uid: String, displayName: String) async throws -> String {
        if let existing = try await getUserDefaultHouseholdId(uid: uid) {
            return existing
        }
        let householdName = displayName.isEmpty ? "My Household" : "\(displayName)'s Household"
        let householdId = try await createHousehold(ownerUid: uid, name: householdName)
        try await addHouseholdMember(householdId: householdId, uid: uid, role: "admin")
        try await updateUserProfile(uid: uid, updates: ["defaultHouseholdId": householdId])
        return householdId
    }
    
    // MARK: - Notifications
    
    func addNotification(householdId: String, notification: AppNotification) async throws {
        let data: [String: Any] = [
            "id": notification.id,
            "title": notification.title,
            "body": notification.body,
            "type": notification.type.rawValue,
            "severity": notification.severity.rawValue,
            "metadata": notification.metadata as Any,
            "createdAt": FieldValue.serverTimestamp(),
            "readAt": notification.readAt as Any
        ]
        
        try await db.collection("households").document(householdId)
            .collection("notifications").document(notification.id)
            .setData(data)
    }
    
    @discardableResult
    func listenToNotifications(householdId: String, limit: Int = 50, onChange: @escaping ([AppNotification]) -> Void) -> ListenerRegistration {
        let listener = db.collection("households").document(householdId)
            .collection("notifications")
            .order(by: "createdAt", descending: true)
            .limit(to: limit)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching notifications: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                let notifications = documents.compactMap { doc -> AppNotification? in
                    guard let firestoreNotification = try? doc.data(as: FirestoreNotification.self) else {
                        return nil
                    }
                    return firestoreNotification.toAppNotification(documentId: doc.documentID)
                }
                
                DispatchQueue.main.async {
                    onChange(notifications)
                }
            }
        
        listeners.append(listener)
        return listener
    }
    
    func markNotificationRead(householdId: String, notificationId: String) async throws {
        try await db.collection("households").document(householdId)
            .collection("notifications").document(notificationId)
            .updateData([
                "readAt": FieldValue.serverTimestamp()
            ])
    }
    
    // MARK: - Transactions
    
    func addTransaction(householdId: String, transaction: Transaction, currency: String) async throws {
        let key = monthKey(for: transaction.date)
        let firestoreTx: [String: Any] = [
            "id": transaction.id.uuidString,
            "amount": transaction.amount,
            "type": transaction.type.rawValue,
            "category": transaction.category,
            "timestamp": Timestamp(date: transaction.date),
            "notes": transaction.notes,
            "currency": currency,
            "monthKey": key,
            "ownerUid": householdId,
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("households").document(householdId)
            .collection("transactions").document(transaction.id.uuidString)
            .setData(firestoreTx)
    }
    
    func getTransactions(householdId: String, limit: Int? = nil) async throws -> [Transaction] {
        var query: Query = db.collection("households").document(householdId)
            .collection("transactions")
            .order(by: "timestamp", descending: true)
        
        if let limit = limit {
            query = query.limit(to: limit)
        }
        
        let snapshot = try await query.getDocuments()
        
        return snapshot.documents.compactMap { doc in
            guard let firestoreTx = try? doc.data(as: FirestoreTransaction.self) else {
                return nil
            }
            return firestoreTx.toTransaction(documentId: doc.documentID)
        }
    }
    
    func getTransactionsForMonth(householdId: String, date: Date) async throws -> [Transaction] {
        let key = monthKey(for: date)
        let snapshot = try await db.collection("households").document(householdId)
            .collection("transactions")
            .whereField("monthKey", isEqualTo: key)
            .order(by: "timestamp", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            guard let firestoreTx = try? doc.data(as: FirestoreTransaction.self) else {
                return nil
            }
            return firestoreTx.toTransaction(documentId: doc.documentID)
        }
    }
    
    func updateTransaction(householdId: String, transaction: Transaction) async throws {
        let updates: [String: Any] = [
            "amount": transaction.amount,
            "category": transaction.category,
            "notes": transaction.notes,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("households").document(householdId)
            .collection("transactions").document(transaction.id.uuidString)
            .updateData(updates)
    }
    
    func deleteTransaction(householdId: String, transactionId: UUID) async throws {
        try await db.collection("households").document(householdId)
            .collection("transactions").document(transactionId.uuidString)
            .delete()
    }
    
    // MARK: - Real-time Listeners
    
    @discardableResult
    func listenToTransactions(householdId: String, onChange: @escaping ([Transaction]) -> Void) -> ListenerRegistration {
        let listener = db.collection("households").document(householdId)
            .collection("transactions")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching transactions: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                let transactions = documents.compactMap { doc -> Transaction? in
                    guard let firestoreTx = try? doc.data(as: FirestoreTransaction.self) else {
                        return nil
                    }
                    return firestoreTx.toTransaction(documentId: doc.documentID)
                }
                
                DispatchQueue.main.async {
                    onChange(transactions)
                }
            }
        
        listeners.append(listener)
        return listener
    }
    
    func removeListener(_ listener: ListenerRegistration?) {
        listener?.remove()
    }
    
    // MARK: - Budgets
    
    func setBudget(householdId: String, amount: Double, category: String?, period: String = "monthly") async throws {
        let budget: [String: Any] = [
            "amount": amount,
            "category": category as Any,
            "period": period,
            "startDate": FieldValue.serverTimestamp(),
            "endDate": NSNull(),
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        let budgetId = category ?? "overall"
        try await db.collection("households").document(householdId)
            .collection("budgets").document(budgetId)
            .setData(budget, merge: true)
    }
    
    func getBudgets(householdId: String) async throws -> [String: Double] {
        let snapshot = try await db.collection("households").document(householdId)
            .collection("budgets")
            .getDocuments()
        
        var budgets: [String: Double] = [:]
        for doc in snapshot.documents {
            if let amount = doc.data()["amount"] as? Double,
               let category = doc.data()["category"] as? String {
                budgets[category] = amount
            }
        }
        
        return budgets
    }

    // MARK: - Monthly Budgets

    func setMonthlyBudget(householdId: String, amount: Double, currency: String, date: Date) async throws {
        guard let range = monthRange(for: date) else { return }
        let key = monthKey(for: date)
        let data: [String: Any] = [
            "amount": amount,
            "currency": currency,
            "startDate": Timestamp(date: range.start),
            "endDate": Timestamp(date: range.end),
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("households").document(householdId)
            .collection("monthlyBudgets").document(key)
            .setData(data, merge: true)
    }

    func getMonthlyBudget(householdId: String, date: Date) async throws -> Double {
        let key = monthKey(for: date)
        let doc = try await db.collection("households").document(householdId)
            .collection("monthlyBudgets").document(key)
            .getDocument()
        
        return doc.data()?["amount"] as? Double ?? 0.0
    }
    
    // MARK: - Batch Operations
    
    func batchMigrateTransactions(householdId: String, transactions: [Transaction], currency: String) async throws {
        let batch = db.batch()
        
        for transaction in transactions {
            let ref = db.collection("households").document(householdId)
                .collection("transactions").document(transaction.id.uuidString)
            let key = monthKey(for: transaction.date)
            let data: [String: Any] = [
                "id": transaction.id.uuidString,
                "amount": transaction.amount,
                "type": transaction.type.rawValue,
                "category": transaction.category,
                "timestamp": Timestamp(date: transaction.date),
                "notes": transaction.notes,
                "currency": currency,
                "monthKey": key,
                "ownerUid": householdId,
                "createdAt": FieldValue.serverTimestamp(),
                "updatedAt": FieldValue.serverTimestamp()
            ]
            
            batch.setData(data, forDocument: ref)
        }
        
        try await batch.commit()
        print("✅ Successfully migrated \(transactions.count) transactions to Firestore")
    }
    
    // MARK: - Cleanup
    
    func removeAllListeners() {
        listeners.forEach { $0.remove() }
        listeners.removeAll()
    }
    
    deinit {
        Task { @MainActor in
            removeAllListeners()
        }
    }
}

// MARK: - Migration Helper

extension FirestoreService {
    /// Migrate local JSON data to Firestore
    func migrateLocalDataToFirestore(householdId: String, transactions: [Transaction], budgets: [String: Double], currency: String) async throws {
        syncStatus = .syncing
        
        do {
            // Migrate transactions in batches of 500 (Firestore limit)
            let batchSize = 500
            for i in stride(from: 0, to: transactions.count, by: batchSize) {
                let end = min(i + batchSize, transactions.count)
                let batch = Array(transactions[i..<end])
                try await batchMigrateTransactions(householdId: householdId, transactions: batch, currency: currency)
            }
            
            // Migrate budgets
            for (category, amount) in budgets {
                try await setBudget(householdId: householdId, amount: amount, category: category)
            }
            
            syncStatus = .synced
            print("✅ Migration completed successfully")
        } catch {
            syncStatus = .error(error.localizedDescription)
            throw error
        }
    }
}

#else
// Stub implementation when Firebase is not available
@MainActor
class FirestoreService: ObservableObject {
    static let shared = FirestoreService()
    
    @Published var syncStatus: SyncStatus = .idle
    
    enum SyncStatus {
        case idle
        case syncing
        case synced
        case error(String)
    }
    
    private init() {
        print("⚠️ FirestoreService: Firebase packages not installed. Add Firebase packages to enable cloud sync.")
        print("📖 See FIREBASE_PACKAGE_SETUP.md for installation instructions.")
    }
    
    func getUserProfile(uid: String) async throws -> FirestoreUserProfile? {
        return nil
    }
    
    func createUserProfile(uid: String, email: String, displayName: String, currency: String = "USD", defaultHouseholdId: String? = nil) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func ensureHouseholdForUser(uid: String, displayName: String) async throws -> String {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }

    func getHouseholdById(_ householdId: String) async throws -> FirestoreHousehold? {
        return nil
    }

    func getHouseholdMemberRole(householdId: String, uid: String) async throws -> String? {
        return nil
    }

    func ensureHouseholdMembership(householdId: String, uid: String) async throws -> String {
        return "member"
    }
    
    func addNotification(householdId: String, notification: AppNotification) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func listenToNotifications(householdId: String, limit: Int = 50, onChange: @escaping ([AppNotification]) -> Void) {
        print("⚠️ FirestoreService: Real-time sync not available without Firebase")
    }
    
    func markNotificationRead(householdId: String, notificationId: String) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func addTransaction(householdId: String, transaction: Transaction, currency: String) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func updateTransaction(householdId: String, transaction: Transaction) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func deleteTransaction(householdId: String, transactionId: UUID) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func listenToTransactions(householdId: String, onChange: @escaping ([Transaction]) -> Void) {
        print("⚠️ FirestoreService: Real-time sync not available without Firebase")
    }
    
    func setBudget(householdId: String, amount: Double, category: String?, period: String = "monthly") async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func getBudgets(householdId: String) async throws -> [String: Double] {
        return [:]
    }
    
    func setMonthlyBudget(householdId: String, amount: Double, currency: String, date: Date) async throws {
        throw NSError(domain: "FirestoreService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Firebase not installed"])
    }
    
    func getMonthlyBudget(householdId: String, date: Date) async throws -> Double {
        return 0.0
    }
    
    func removeAllListeners() { }
}
#endif

