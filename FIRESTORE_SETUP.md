# Firestore Setup Guide

This document provides detailed instructions for setting up Cloud Firestore for FinTrack.

## Quick Setup (5 minutes)

### 1. Create Firestore Database

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your FinTrack project
3. Click **Firestore Database** in the left sidebar
4. Click **Create database**
5. Select **Start in test mode** (for development)
6. Choose your preferred region (closest to your users)
7. Click **Enable**

### 2. Deploy Security Rules

1. In Firestore Database, go to **Rules** tab
2. Copy the contents of `firestore.rules` from this project
3. Paste into the rules editor
4. Click **Publish**

### 3. Enable Offline Persistence

Offline persistence is already enabled in the app code. No additional configuration needed.

## Data Structure

### Collections & Documents

```
users/{userId}
├── email: string
├── displayName: string
├── preferredCurrency: string (e.g., "USD")
├── locale: string (e.g., "en_US")
├── notificationsEnabled: boolean
├── createdAt: timestamp
└── updatedAt: timestamp

users/{userId}/transactions/{transactionId}
├── amount: number
├── type: string ("income" | "expense")
├── category: string
├── timestamp: timestamp (transaction date)
├── notes: string (optional)
├── currency: string (e.g., "USD")
├── createdAt: timestamp
└── updatedAt: timestamp

users/{userId}/budgets/{budgetId}
├── amount: number
├── category: string (optional, null for overall budget)
├── period: string ("monthly" | "yearly")
├── startDate: timestamp
├── endDate: timestamp (optional)
├── createdAt: timestamp
└── updatedAt: timestamp

users/{userId}/settings/{settingId}
└── [Various app settings]
```

## Security Rules Explanation

The security rules ensure:

1. **User Isolation**: Users can only access their own data
2. **Data Validation**: Required fields and types are enforced
3. **Immutable Fields**: Critical fields (amounts, dates) cannot be changed after creation
4. **No Malicious Updates**: Email addresses cannot be changed via client
5. **Type Safety**: Numbers must be positive, timestamps must be valid

## Testing Security Rules

### Using Firebase Emulator (Recommended)

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Initialize emulators:
   ```bash
   firebase init emulators
   ```

4. Start emulators:
   ```bash
   firebase emulators:start
   ```

5. Update app to point to emulator (in development):
   ```swift
   // In FinTrackApp.swift
   #if DEBUG
   let settings = Firestore.firestore().settings
   settings.host = "localhost:8080"
   settings.isPersistenceEnabled = false
   settings.isSSLEnabled = false
   Firestore.firestore().settings = settings
   #endif
   ```

### Manual Testing in Console

1. Go to Firestore Database in Firebase Console
2. Try to create/read documents as different users
3. Verify permissions work as expected

## Data Migration from Local Storage

To migrate existing local JSON data to Firestore:

1. **Export Local Data**
   - Use the app's export feature to get a CSV of all transactions
   - Save user budgets separately

2. **Import to Firestore**
   - Use Firebase Admin SDK or Firebase CLI
   - Create a migration script (example below)

3. **Migration Script** (Node.js example):

```javascript
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function migrateTransactions(userId, transactions) {
  const batch = db.batch();
  
  transactions.forEach(tx => {
    const ref = db.collection('users').doc(userId)
                  .collection('transactions').doc(tx.id);
    batch.set(ref, {
      amount: tx.amount,
      type: tx.type,
      category: tx.category,
      timestamp: admin.firestore.Timestamp.fromDate(new Date(tx.date)),
      notes: tx.notes || '',
      currency: tx.currency || 'USD',
      createdAt: admin.firestore.FieldValue.serverTimestamp()
    });
  });
  
  await batch.commit();
  console.log(`Migrated ${transactions.length} transactions for user ${userId}`);
}

// Usage:
// migrateTransactions('user-id-here', transactionsArray);
```

## Firestore Indexes

For optimal query performance, create these indexes:

1. **Transactions by Date**
   - Collection: `users/{userId}/transactions`
   - Fields: `timestamp` (Descending), `type` (Ascending)

2. **Transactions by Category**
   - Collection: `users/{userId}/transactions`
   - Fields: `category` (Ascending), `timestamp` (Descending)

3. **Budgets by Period**
   - Collection: `users/{userId}/budgets`
   - Fields: `period` (Ascending), `startDate` (Descending)

### Creating Indexes

1. Go to Firestore Database → Indexes
2. Click **Create Index**
3. Enter collection path
4. Add fields with sort order
5. Click **Create**

Or let Firebase auto-create them when you run queries that need them.

## Backup Strategy

### Automated Backups

1. Go to **Firestore Database** → **Backups**
2. Click **Set up automated backups**
3. Choose frequency (daily recommended)
4. Select backup location
5. Enable

### Manual Export

```bash
# Export all collections
gcloud firestore export gs://[BUCKET_NAME]

# Import from backup
gcloud firestore import gs://[BUCKET_NAME]/[EXPORT_PATH]
```

## Cost Optimization

### Free Tier Limits
- **Stored data**: 1 GiB
- **Document reads**: 50,000/day
- **Document writes**: 20,000/day
- **Document deletes**: 20,000/day

### Best Practices
1. **Use batch writes**: Combine multiple writes into batches
2. **Cache locally**: Use offline persistence to reduce reads
3. **Optimize queries**: Use indexes and limit result sets
4. **Paginate results**: Don't load all data at once
5. **Delete old data**: Archive or delete transactions older than X years

## Monitoring

### Enable Monitoring

1. Go to Firestore Database → **Usage** tab
2. Monitor reads, writes, and storage
3. Set up alerts for unusual activity

### Performance Monitoring

1. Enable Firebase Performance Monitoring
2. Track query performance
3. Identify slow queries

## Troubleshooting

### Common Issues

**"Permission denied" errors**
- Check security rules are deployed
- Verify user is authenticated
- Check userId matches request.auth.uid

**"Missing required fields" errors**
- Verify all required fields are present in write operations
- Check field types match rules

**Slow queries**
- Create composite indexes for complex queries
- Use pagination
- Consider denormalization for frequent reads

**Offline sync conflicts**
- Use server timestamps for conflict resolution
- Implement last-write-wins or custom merge logic

## Support

For issues:
- Firebase Console → Support → Contact Support
- [Firebase Documentation](https://firebase.google.com/docs/firestore)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/google-cloud-firestore)

---

*Last updated: November 2025*
















