# Fintrack Firestore Schema

This schema complements Firebase Auth. All user data lives under `users/{uid}` and is scoped by rules.

## Collections

### `users/{uid}`
User profile and preferences.

Fields:
- `email` (string, required)
- `displayName` (string, required)
- `preferredCurrency` (string, required)
- `locale` (string, required)
- `notificationsEnabled` (bool, required)
- `phoneNumber` (string, optional)
- `hasTOTP` (bool, optional)
- `createdAt` (timestamp, required)
- `updatedAt` (timestamp, required)

Child collections:
- `transactions`
- `budgets`
- `monthlyBudgets`
- `settings`
- `summaries` (server-managed)
- `devices` (optional)

### `users/{uid}/transactions/{transactionId}`
Individual income/expense records.

Fields:
- `amount` (number, required)
- `type` (string, required: "income" | "expense")
- `category` (string, required)
- `timestamp` (timestamp, required)
- `notes` (string, optional)
- `currency` (string, required)
- `monthKey` (string, required: "YYYY-MM")
- `ownerUid` (string, required)
- `createdAt` (timestamp, required)
- `updatedAt` (timestamp, required)

### `users/{uid}/budgets/{budgetId}`
Category or overall budgets.

Fields:
- `amount` (number, required)
- `category` (string or null)
- `period` (string, required: "monthly" | "yearly")
- `startDate` (timestamp, required)
- `endDate` (timestamp, optional)
- `createdAt` (timestamp, required)
- `updatedAt` (timestamp, required)

### `users/{uid}/monthlyBudgets/{yyyyMM}`
Overall monthly budgets.

Fields:
- `amount` (number, required)
- `currency` (string, required)
- `startDate` (timestamp, required)
- `endDate` (timestamp, required)
- `createdAt` (timestamp, required)
- `updatedAt` (timestamp, required)

### `users/{uid}/settings/notifications`
Notification preferences and last sent tracking.

Fields:
- `largeTransactionEnabled` (bool)
- `largeTransactionThreshold` (number)
- `lowBalanceEnabled` (bool)
- `lowBalanceThreshold` (number)
- `budgetAlertEnabled` (bool)
- `budgetWarningPercentage` (number)
- `weeklySummaryEnabled` (bool)
- `weeklySummaryDay` (number 1..7)
- `emailNotificationsEnabled` (bool)
- `emailAddress` (string)
- `lastWeeklySummarySent` (timestamp, optional)
- `lastBudgetAlertSent` (map<string,timestamp>, optional)
- `lastLowBalanceAlertSent` (timestamp, optional)
- `updatedAt` (timestamp)

### `users/{uid}/summaries/{yyyyMM}` (server-managed)
Precomputed aggregates for charts and alerts.

Fields:
- `incomeTotal` (number)
- `expenseTotal` (number)
- `balance` (number)
- `categoryTotals` (map<string, number>)
- `transactionCount` (number)
- `updatedAt` (timestamp)

### `users/{uid}/devices/{deviceId}` (optional)
Push notification tokens per device.

Fields:
- `fcmToken` (string)
- `platform` (string)
- `createdAt` (timestamp)
- `lastSeenAt` (timestamp)

## Relationships
- Firebase Auth `uid` is the root key for all data.
- `ownerUid` mirrors the parent `uid` to support server analytics.

## Security Model
- Client read/write is restricted to `users/{uid}` where `uid == request.auth.uid`.
- Role or admin fields are blocked from client writes.
- Transactions require `ownerUid` and `monthKey` validation.
- Summaries are read-only from clients (server writes only).

## Indexes
See `firestore.indexes.json` for composite indexes:
- `monthKey + timestamp`
- `type + timestamp`
- `category + timestamp`

## Scalability and Security Best Practices
- Use `monthKey` for efficient monthly queries.
- Store large files in Firebase Storage (receipts), not Firestore.
- Encrypt sensitive fields (e.g., `notes`) before upload.
- Use Cloud Functions to maintain `summaries`.
- Paginate transaction queries for large datasets.


