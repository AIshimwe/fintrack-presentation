import admin from "firebase-admin";

const projectId = process.env.FIRESTORE_PROJECT_ID;
if (!projectId) {
  console.error("Missing FIRESTORE_PROJECT_ID env var.");
  process.exit(1);
}

admin.initializeApp({
  projectId,
  credential: admin.credential.applicationDefault(),
});

const db = admin.firestore();
const dryRun = process.env.DRY_RUN === "1";
const limitUsers = process.env.LIMIT_USERS
  ? Number.parseInt(process.env.LIMIT_USERS, 10)
  : undefined;

function monthKey(date) {
  const year = date.getUTCFullYear();
  const month = date.getUTCMonth() + 1;
  return `${year}-${String(month).padStart(2, "0")}`;
}

async function backfillUserTransactions(userDoc) {
  const userId = userDoc.id;
  const txRef = db.collection("users").doc(userId).collection("transactions");
  const snapshot = await txRef.get();

  if (snapshot.empty) {
    return { userId, updated: 0, skipped: 0 };
  }

  const writer = db.bulkWriter();
  let updated = 0;
  let skipped = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const needsOwner = data.ownerUid !== userId;
    const needsMonthKey = !data.monthKey && data.timestamp;

    if (!needsOwner && !needsMonthKey) {
      skipped += 1;
      continue;
    }

    const updates = {};
    if (needsOwner) updates.ownerUid = userId;
    if (needsMonthKey) updates.monthKey = monthKey(data.timestamp.toDate());

    if (dryRun) {
      updated += 1;
      continue;
    }

    writer.update(doc.ref, updates);
    updated += 1;
  }

  if (!dryRun) {
    await writer.close();
  }

  return { userId, updated, skipped };
}

async function run() {
  console.log(`Backfill starting (dryRun=${dryRun})`);
  const usersRef = db.collection("users");
  const usersSnap = await usersRef.get();
  const users = limitUsers ? usersSnap.docs.slice(0, limitUsers) : usersSnap.docs;

  let totalUpdated = 0;
  let totalSkipped = 0;

  for (const userDoc of users) {
    const result = await backfillUserTransactions(userDoc);
    totalUpdated += result.updated;
    totalSkipped += result.skipped;
    console.log(
      `User ${result.userId}: updated=${result.updated} skipped=${result.skipped}`
    );
  }

  console.log(`Done. updated=${totalUpdated} skipped=${totalSkipped}`);
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});


