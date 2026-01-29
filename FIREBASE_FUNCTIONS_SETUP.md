## Firebase OTP Functions Setup

FinTrack now assumes that OTP generation and delivery are handled by a pair of Firebase Cloud Functions instead of the on-device email helper. Follow the steps below to provision those endpoints and wire them to the app.

### 1. Prerequisites
- Firebase project with Email/Password auth enabled.
- Node.js 18+, Firebase CLI (`npm install -g firebase-tools`).
- An email provider API key (SendGrid, Resend, Mailgun, etc.).

### 2. Initialize Functions
```bash
firebase login
firebase use <your-project-id>
firebase init functions --language typescript --linting eslint --node 18 --test-runner jest
```

### 3. Install Mail Provider SDK
Example using SendGrid:
```bash
cd functions
npm install @sendgrid/mail
```

### 4. Sample Cloud Functions
Create `functions/src/otp.ts`:
```ts
import * as functions from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import sgMail from "@sendgrid/mail";

admin.initializeApp();
sgMail.setApiKey(process.env.SENDGRID_API_KEY!);

const OTP_TTL_SECONDS = 300;

function generateOtp(): string {
  return Math.floor(100000 + Math.random() * 900000).toString();
}

export const requestOtpEmail = functions.onRequest(async (req, res) => {
  const { email } = req.body;
  if (!email) {
    res.status(400).json({ success: false, message: "Missing email" });
    return;
  }

  const otp = generateOtp();
  const expiresAt = Date.now() + OTP_TTL_SECONDS * 1000;

  await admin.firestore().collection("otpRequests").doc(email).set({
    email,
    otp,
    expiresAt,
    attempts: 0,
  });

  await sgMail.send({
    to: email,
    from: "noreply@yourdomain.com",
    subject: "FinTrack Verification Code",
    html: `<p>Your FinTrack verification code is <strong>${otp}</strong>. It expires in 5 minutes.</p>`,
  });

  res.json({ success: true });
});

export const verifyOtpCode = functions.onRequest(async (req, res) => {
  const { email, code } = req.body;
  if (!email || !code) {
    res.status(400).json({ success: false, message: "Missing parameters" });
    return;
  }

  const snapshot = await admin.firestore().collection("otpRequests").doc(email).get();
  if (!snapshot.exists) {
    res.status(404).json({ success: false, message: "OTP not found" });
    return;
  }

  const data = snapshot.data() as { otp: string; expiresAt: number; attempts: number };
  if (Date.now() > data.expiresAt) {
    res.status(410).json({ success: false, message: "OTP expired" });
    return;
  }
  if (data.attempts >= 5) {
    res.status(429).json({ success: false, message: "Too many attempts" });
    return;
  }

  if (data.otp === code) {
    await snapshot.ref.delete();
    res.json({ success: true });
  } else {
    await snapshot.ref.update({ attempts: admin.firestore.FieldValue.increment(1) });
    res.status(401).json({ success: false, message: "Invalid code" });
  }
});
```

Deploy:
```bash
firebase deploy --only functions:requestOtpEmail,functions:verifyOtpCode
```

### 5. Secure the Endpoints
- Restrict the functions to authenticated requests by inspecting the Firebase ID token (`Authorization: Bearer <token>`).
- Update the sample to read `req.headers.authorization`, verify it via `firebase-admin/auth`, and reject missing/invalid tokens.
- Enable App Check if you want to restrict requests to registered app instances.

### 6. Configure the App
Edit `Fintrack 5.0/Config/FirebaseBackendConfig.swift`:
```swift
private static let projectId: String = "your-project-id"
private static let region: String = "us-central1"
private static let requestOtpFunction: String = "requestOtpEmail"
private static let verifyOtpFunction: String = "verifyOtpCode"
```

The app now calls those endpoints through `FirebaseOTPService`. Remote OTP is used automatically when both URLs resolve; otherwise it falls back to the on-device email helper for development.

### 7. Monitoring & Alerts
- Use Cloud Logging or Crashlytics custom logs to monitor OTP send volume.
- Consider adding Firestore TTL indexing to automatically purge stale OTP documents.
- Set up alerting (PagerDuty, Slack) if function error rates spike.









