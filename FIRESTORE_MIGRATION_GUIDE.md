# Firestore Migration Guide

This guide explains how to complete the migration from local JSON storage to Firestore as the single source of truth.

## Current State

- ✅ Firebase Auth integrated
- ✅ Firestore security rules defined
- ✅ FirestoreService skeleton created
- ⏳ ViewModels still use local JSON storage
- ⏳ Migration utilities ready but not triggered

## Migration Steps

### Phase 1: Update ViewModels

1. **Update TransactionViewModel to use Firestore**

```swift
@MainActor
class TransactionViewModel: ObservableObject {
    @Published private(set) var transactions: [Transaction] = []
    @Published var monthlyBudget: Double = 0.0
    
    private let firestoreService = FirestoreService.shared
    private var userId: String?
    
    func setUserId(_ uid: String) {
        self.userId = uid
        loadFirestoreData()
    }
    
    private func loadFirestoreData() {
        guard let userId = userId else { return }
        
        // Set up real-time listener
        firestoreService.listenToTransactions(userId: userId) { [weak self] transactions in
            self?.transactions = transactions
        }
        
        // Load budgets
        Task {
            if let budgets = try? await firestoreService.getBudgets(userId: userId) {
                await MainActor.run {
                    self.budgets = budgets
                }
            }
        }
    }
    
    func addTransaction(_ transaction: Transaction) {
        guard let userId = userId else { return }
        
        Task {
            do {
                try await firestoreService.addTransaction(
                    userId: userId,
                    transaction: transaction,
                    currency: CurrencyManager.shared.currencyCode
                )
                // Real-time listener will update transactions automatically
            } catch {
                print("Error adding transaction: \(error)")
            }
        }
    }
}
```

2. **Update AuthViewModel to trigger migration**

```swift
func signup(fullName: String, email: String, password: String) {
    // ... existing signup code ...
    
    // After successful signup
    Task {
        do {
            // Create user profile in Firestore
            try await FirestoreService.shared.createUserProfile(
                uid: session.uid,
                email: session.email ?? "",
                displayName: fullName,
                currency: CurrencyManager.shared.currencyCode
            )
            
            // Set userId in TransactionViewModel
            await MainActor.run {
                transactionVM.setUserId(session.uid)
            }
        } catch {
            print("Error creating user profile: \(error)")
        }
    }
}

func login(email: String, password: String) {
    // ... existing login code ...
    
    // After successful login
    Task {
        await MainActor.run {
            transactionVM.setUserId(session.uid)
        }
    }
}
```

### Phase 2: One-Time Data Migration

Add a migration flag to UserDefaults to ensure migration happens only once:

```swift
extension UserDefaults {
    var hasCompletedFirestoreMigration: Bool {
        get { bool(forKey: "hasCompletedFirestoreMigration") }
        set { set(newValue, forKey: "hasCompletedFirestoreMigration") }
    }
}
```

Trigger migration on first login after update:

```swift
func performMigrationIfNeeded() {
    guard !UserDefaults.standard.hasCompletedFirestoreMigration,
          let userId = authVM.session?.uid else {
        return
    }
    
    Task {
        do {
            // Load local data
            let localTransactions = TransactionStore.shared.loadTransactions()
            let localBudgets = TransactionStore.shared.loadBudgets()
            let currency = CurrencyManager.shared.currencyCode
            
            // Migrate to Firestore
            try await FirestoreService.shared.migrateLocalDataToFirestore(
                userId: userId,
                transactions: localTransactions,
                budgets: localBudgets,
                currency: currency
            )
            
            // Mark as completed
            UserDefaults.standard.hasCompletedFirestoreMigration = true
            
            // Optionally clear local storage
            try? TransactionStore.shared.resetTransactionsAndBudgets(for: userEmail)
            
            print("✅ Migration completed successfully")
        } catch {
            print("❌ Migration failed: \(error)")
        }
    }
}
```

### Phase 3: Update UI Components

1. **Remove local storage dependencies**
   - Remove `TransactionStore` usage from ViewModels
   - Update all transaction operations to use Firestore
   - Keep `TransactionStore` as a backup/export utility

2. **Add sync indicators**

```swift
struct SyncIndicator: View {
    @ObservedObject var firestoreService = FirestoreService.shared
    
    var body: some View {
        switch firestoreService.syncStatus {
        case .idle:
            EmptyView()
        case .syncing:
            HStack {
                ProgressView()
                    .scaleEffect(0.7)
                Text("Syncing...")
                    .font(.caption)
            }
        case .synced:
            Image(systemName: "checkmark.icloud.fill")
                .foregroundColor(.green)
        case .error(let message):
            HStack {
                Image(systemName: "exclamationmark.icloud.fill")
                    .foregroundColor(.red)
                Text(message)
                    .font(.caption)
            }
        }
    }
}
```

### Phase 2.1: Backfill Existing Firestore Transactions

If you already have transactions stored without `ownerUid` or `monthKey`, run the
backfill script before enforcing the new rules:

```
cd scripts
npm init -y
npm install firebase-admin
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export FIRESTORE_PROJECT_ID="your-project-id"
export DRY_RUN=1
node firestore-backfill-transactions.mjs
```

Then re-run without `DRY_RUN` to write updates.

### Phase 4: Testing

1. **Test offline mode**
   - Enable airplane mode
   - Add/edit transactions
   - Disable airplane mode
   - Verify sync occurs

2. **Test multi-device sync**
   - Login on Device A
   - Add transaction
   - Login on Device B
   - Verify transaction appears

3. **Test data consistency**
   - Compare local vs Firestore data
   - Verify no duplicates
   - Check timezone handling

### Phase 5: Cleanup

1. Remove or deprecate local JSON storage
2. Update documentation
3. Inform users about cloud sync feature
4. Monitor Firebase usage metrics

## Implementation Checklist

- [ ] Update `TransactionViewModel` to use Firestore
- [ ] Update `AuthViewModel` to trigger migration
- [ ] Add migration logic in app initialization
- [ ] Test migration with sample data
- [ ] Add sync status indicators in UI
- [ ] Test offline functionality
- [ ] Test multi-device sync
- [ ] Update user documentation
- [ ] Monitor Firestore quotas
- [ ] Set up Firebase monitoring alerts

## Rollback Plan

If issues arise, you can roll back:

1. Re-enable `TransactionStore` usage
2. Disable Firestore queries
3. Keep authentication with Firebase
4. Fix issues and retry migration

## Performance Optimization

Once migrated, implement these optimizations:

1. **Pagination**
   ```swift
   func loadMoreTransactions(lastDocument: DocumentSnapshot?) async throws
   ```

2. **Caching**
   ```swift
   var cachedTransactions: [Transaction] = []
   ```

3. **Batch Operations**
   ```swift
   func batchUpdateTransactions(_ transactions: [Transaction]) async throws
   ```

4. **Indexes**
   - Create composite indexes for common queries
   - Index by timestamp + type
   - Index by category + timestamp

## Monitoring

After migration, monitor:

1. **Firestore Metrics**
   - Read/write operations per day
   - Storage usage
   - Error rates

2. **App Performance**
   - Query latency
   - Sync time
   - Offline capability

3. **User Experience**
   - Login time
   - Transaction load time
   - UI responsiveness

---

**Note**: Complete migration is estimated at 4-6 hours of development time, including testing.



