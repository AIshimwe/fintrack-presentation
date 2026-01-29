# Firestore Backfill Scripts

## Backfill transaction fields

Adds `ownerUid` and `monthKey` to transaction documents that predate the stricter
rules.

Prereqs:
- Node.js 18+
- Service account or ADC credentials
- `firebase-admin` installed in this folder:
  - `cd scripts`
  - `npm init -y`
  - `npm install firebase-admin`

Run (dry run):
```
cd scripts
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export FIRESTORE_PROJECT_ID="your-project-id"
export DRY_RUN=1
node firestore-backfill-transactions.mjs
```

Run (write):
```
cd scripts
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account.json"
export FIRESTORE_PROJECT_ID="your-project-id"
unset DRY_RUN
node firestore-backfill-transactions.mjs
```

Optional:
- `LIMIT_USERS=10` to cap user processing during testing.


