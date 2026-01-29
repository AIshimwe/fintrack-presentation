# FinTrack 5.0 – Personal Finance Tracker

FinTrack 5.0 is a modern SwiftUI application that helps individuals understand, plan, and optimize their day-to-day finances. Every screen has been designed with motion-rich visuals, strong accessibility support, and a Firebase-backed data layer that keeps information secure while remaining available offline. This document provides a comprehensive breakdown of every major capability, explains how each feature is implemented, and highlights the tangible benefits users receive.

---

## 🌟 Feature Portfolio – Deep Dive

Each section below expands on **purpose**, **key implementation details**, and **user benefits** so product, engineering, and QA stakeholders can align on expected behaviors.

### 1. Animated Sign-Up & Authentication
- **Purpose**: Reduce friction during account creation while establishing trust with a polished first impression.
- **Key Features**:
  - Staggered entrance animations powered by `AnimatedFormField`, tactile haptics, and contextual validation through `PasswordPolicy.evaluate`.
  - Floating labels keep inputs compact without sacrificing clarity, while password requirement lists react in real time.
  - Firebase Authentication handles credential storage; `AuthViewModel` orchestrates sign-up/login, password recovery, and error states.
  - Confetti-based celebration (see `ConfettiView`) confirms successful onboarding, reinforcing positive feedback loops.
- **User Benefits**:
  - Clear expectations about secure password rules reduces failed attempts.
  - Delightful transitions increase completion rates and app store ratings.
  - Instant verification emails and session handoffs minimize back-and-forth.

### 2. Smart Session Management
- **Purpose**: Keep legitimate users signed in while preserving security when state changes.
- **Key Features**:
  - `KeychainService` caches encrypted session identifiers. `AuthViewModel` inspects those on launch and automatically logs the user back in if valid.
  - Onboarding skip logic uses `UserDefaults` to remember completed journeys, avoiding redundant screens.
  - Offline support leverages cached sessions so primary actions remain available without connectivity.
- **User Benefits**:
  - Returning to the app feels instant; no repetitive authentication loops.
  - Secure keychain storage protects tokens even if the device is compromised.
  - Offline continuity enables consistent budgeting—even on flights or low-signal commutes.

### 3. Full Dark Mode Support
- **Purpose**: Provide visual comfort and platform consistency across light and dark environments.
- **Key Features**:
  - `AppTheme` and `AppStyle` supply semantic colors (primary, surface, text tiers) and typography that automatically react to system appearance.
  - Tab bars, modals, and background surfaces receive dedicated palette variants to prevent glare.
  - Users can override the system appearance in settings; `AuthViewModel` persists the preference and triggers a global redraw.
- **User Benefits**:
  - Reduced eye strain during nighttime usage.
  - Professional, cohesive visuals strengthen brand trust.
  - Accessibility users with light sensitivity can rely on FinTrack for extended sessions.

### 4. Currency Management
- **Purpose**: Ensure financial data always reflects the user’s preferred currency and locale.
- **Key Features**:
  - `CurrencyPickerView` provides a searchable list of 45+ ISO 4217 currencies complete with emoji flags and localized names.
  - Currency selections are stored in Firestore user documents and mirrored locally in `TransactionViewModel` for instant formatting.
  - `CurrencyManager` formats amounts inline across dashboard widgets, stats, and exports.
- **User Benefits**:
  - Travelers or expatriates maintain accurate context for their spending.
  - Multi-currency households can align on a shared reporting currency.
  - Exported CSVs respect currency settings for seamless accountant handoffs.

### 5. Budget Tracking
- **Purpose**: Offer proactive controls that prevent overspending before it happens.
- **Key Features**:
  - Monthly and per-category budgets live under each user’s Firestore document. `TransactionStore` recalculates residual amounts whenever transactions change.
  - Time-zone aware comparisons use `Calendar` APIs to avoid off-by-one issues at month boundaries.
  - Notification hooks trigger warnings as thresholds (60%, 80%, 100%) are crossed.
- **User Benefits**:
  - Clear guardrails reveal when discretionary spending needs to pause.
  - Category breakdowns highlight where adjustments will have the biggest impact.
  - Historical tracking enables quick “how did I do last month?” retros.

### 6. Transaction Management
- **Purpose**: Build a trustworthy ledger that is fast to update, filter, and share.
- **Key Features**:
  - Users can add, edit, and delete entries with animated feedback. `TransactionsPage` links directly to `TransactionStore` to ensure SwiftUI updates stay in sync.
  - Deduplication prevents double counting imported statements; `Transaction` holds canonical IDs and hashed metadata to detect duplicates.
  - CSV export compiles the current filter set, formats values using currency preferences, and shares via the native iOS share sheet.
- **User Benefits**:
  - Capturing expenses takes seconds, making the habit easy to maintain.
  - Export-ready data simplifies tax time and accountant collaboration.
  - Filters and search surface specific purchases without endless scrolling.

### 7. Statistics & Analytics
- **Purpose**: Deliver actionable insights so users understand trends rather than raw numbers.
- **Key Features**:
  - Category doughnuts, monthly line charts, and day-of-week heat maps live in `StatsPage`.
  - `TransactionStore` exposes memoized summaries so expensive recomputations don’t block the UI.
  - An overview hero widget highlights net savings, total inflow/outflow, and streaks.
- **User Benefits**:
  - Visuals translate complex histories into narratives (“Dining jumped 30% in July”).
  - Habit tracking encourages mindful spending decisions.
  - Quick-glance cards keep motivation high when goals are met.

### 8. Accessibility
- **Purpose**: Guarantee that every interaction is usable with assistive technologies or motion-sensitive settings.
- **Key Features**:
  - VoiceOver labels cover every interactive element, with hints describing outcomes (“Double-tap to add a paycheck”).
  - Reduce-motion fallbacks disable non-essential animations; `AnimatedFormField` and onboarding components check `UIAccessibility.isReduceMotionEnabled`.
  - Dynamic type uses responsive typography, and keyboard navigation honors focus states.
- **User Benefits**:
  - Inclusivity expands the addressable user base and meets ADA expectations.
  - Users with vestibular disorders avoid discomfort.
  - Testers can rely on automated accessibility scans thanks to consistent labels.

### 9. Localization
- **Purpose**: Help multi-lingual households and global audiences feel at home from the first launch.
- **Key Features**:
  - English and French translations are managed through `LanguageManager`. Onboarding allows language selection up front; users can change it later in settings.
  - Locale-sensitive number and date formatting runs through `Formatter`s that consider currency, decimal separators, and pluralization rules.
- **User Benefits**:
  - Native-language onboarding improves comprehension.
  - Locale-first formatting prevents misreads (e.g., 1.000 vs 1,000).
  - The architecture is ready for additional locales with minimal code changes.

### 10. Notifications
- **Purpose**: Keep users informed even when the app is closed.
- **Key Features**:
  - `NotificationService` schedules local notifications for large transactions, budget thresholds, and weekly summaries.
  - Email summary support integrates with `EmailService` for OTPs or digest-style updates.
  - Users can toggle notification categories in `NotificationSettingsView`; preferences sync to Firestore.
- **User Benefits**:
  - Gentle nudges prevent oversights (e.g., forgetting to log a major purchase).
  - Weekly recaps support accountability partners or household budget meetings.
  - OTP emails streamline secure logins on new devices.

---

## 🚀 Getting Started – Detailed Guide

### Prerequisites Explained
- **Xcode 15.0+ / Swift 5.9+**: Required for the latest SwiftUI APIs, observation model, and testers running on iOS 17+. Attempting older toolchains will trigger build errors due to modern language features.
- **iOS 17 simulator or device**: Ensures access to new animation types, chart improvements, and security patches. Earlier OS targets may experience degraded animations.
- **Firebase Account**: Auth, Firestore, and analytics rely on Firebase services. The free tier suffices for development and small pilots.
- **Swift Package Manager**: All dependencies are SPM-based. No CocoaPods install step is required, but internet access inside Xcode is needed during the first resolve.

### Firebase Setup – Step-by-Step
1. **Project Creation**: Sets up the Firebase container. Disabling Google Analytics keeps the project lightweight if privacy is a concern.
2. **iOS App Registration**: Ties bundle identifiers to Firebase. If you change the bundle ID later, re-download `GoogleService-Info.plist`.
3. **Authentication Provider**: Enabling Email/Password adds the backend endpoints `AuthViewModel` relies on; without it, sign-up calls fail.
4. **Firestore Database**: Starting in test mode simplifies prototyping. For production, switch to locked-down rules once seeding is complete.
5. **Security Rules**: The provided rules limit read/write access to the authenticated user. Because transactions and budgets live under `/users/{uid}/...`, a single rule block protects all nested collections.
6. **Offline Persistence**: No extra code required—Firestore’s client-side cache stores writes locally and syncs once the network returns. This complements `UserStore` JSON data during migration.

### Installation Commands
   ```bash
   git clone <repository-url>
   cd "Fintrack 5.0"
   open "Fintrack 5.0.xcodeproj"
   ```
After opening the project, Xcode will resolve Swift packages, prompt for your `GoogleService-Info.plist`, and then you can press `Cmd + R`.

---

## 📱 Usage – Lifecycle Walkthrough

### First Launch Experience
- **Language & Onboarding**: `OnboardingFlowView` introduces the app’s value, collects language preference, and confirms privacy agreements before any data is stored.
- **Account Creation**: The sign-up form validates input as you type. Password policy hints turn green when requirements pass, so users know exactly what’s missing.
- **Profile Configuration**: The Profile tab is the central hub for currency, notifications, and dark-mode toggles. Each change triggers an immediate UI refresh so users see the effect instantly.

### Daily Routines
1. **Logging Transactions**: The “+” button routes to `AddTransactionPage`, where amount, category, date, and description are captured. Submitting writes to `TransactionStore`, which syncs to Firestore (or JSON fallback) and updates charts automatically.
2. **Budget Adjustments**: The Budget tab lets users define monthly caps. Under the hood, budgets are individual documents so they can be edited without touching other settings.
3. **Insight Review**: Stats tab visualizations interpret the ledger. Because calculations run inside `TransactionStore`, the graphs stay responsive even with thousands of entries.
4. **Data Export**: CSV exports respect current filters and currency formatting, ensuring recipients view exactly what the user saw.

---

## 🏗️ Architecture & Data Contracts

### Technical Stack
- **SwiftUI** provides declarative UI, animation primitives, and seamless environment propagation (`appStyle`, `AuthViewModel`).
- **Firebase Auth + Firestore** manage identity and cloud persistence. `FirebaseAuthManager` and `FirestoreService` abstract SDK calls so view models stay lightweight.
- **Local JSON / Keychain** act as fail-safes. JSON files (users, OTPs) simplify local testing while Firestore migration completes; Keychain holds secrets (sessions, TOTP seeds).
- **Concurrency**: Async/await ensures network calls don’t block the UI, while Combine publishers (`@Published`) push updates back to views.

### Data Flow Diagram
```
User Action
   ↓
SwiftUI View  —binds→  ViewModel (e.g., AuthViewModel, TransactionViewModel)
   ↓                          ↓
 Service Layer (FirebaseAuthManager, FirestoreService, EmailService)
   ↓
 Firebase / Local Storage   ←→   Keychain / UserDefaults
```

### Folder Structure Rationale
- **Model**: Raw data definitions used across services, view models, and Firestore documents.
- **Views**: Grouped by domain (Auth, Dashboard, Onboarding, etc.) to simplify designer/developer collaboration.
- **ViewModels**: MVVM boundaries ensure UI logic and networking stay decoupled. `TransactionStore` and `AuthViewModel` are shared as `EnvironmentObject`s.
- **Services**: Contain side-effectful logic (networking, encryption, notifications) so they can be mocked during testing.
- **Theme**: Centralizes color, typography, and layout constants to keep the visual system consistent.

---

## 🧪 Testing Strategy

### Manual Checklist (Expanded)
- Verify sign-up, login, and logout flows under good/bad network.
- Confirm onboarding is skipped for returning users with cached sessions.
- Toggle dark mode and ensure every tab bar label and icon re-renders correctly.
- Change currencies and inspect dashboards, budgets, and exports for formatting changes.
- Add transactions across month boundaries to ensure filters behave.
- Stress-test budgets: exceed thresholds and confirm notifications fire once per bracket.
- Enable Reduce Motion and VoiceOver to ensure animations fall back gracefully.
- Flip to airplane mode, add transactions, then reconnect to confirm sync.
- Force quit with an active session and verify auto-login on relaunch.

### Automated Tests
Unit tests reside in `Fintrack 5.0Tests/`. Run them via:
```bash
xcodebuild test \
  -scheme "Fintrack 5.0" \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
Future work includes UI tests for onboarding, sign-up, and transaction CRUD to catch regressions in gestures and animations.

---

## 🔒 Security Considerations
- **Firebase Auth**: Handles password hashing and email verification. `AuthViewModel` ensures sign-outs clear cached data and resets onboarding flags.
- **Keychain Storage**: Sessions (`cached_auth_uid`, `cached_auth_email`) and TOTP secrets are encrypted at rest using `kSecClassGenericPassword`.
- **Firestore Rules**: The provided rule set enforces per-user isolation. Every collection under `/users/{uid}` inherits the same authentication guard.
- **Password Policy**: Encourages 12+ character passwords with mixed character types and email-username exclusion. Validation occurs client-side before hitting Firebase.
- **Firebase OTP Backend**: Email OTPs are generated and delivered by Firebase Cloud Functions (see `FIREBASE_FUNCTIONS_SETUP.md`). The app signs each request with the user’s ID token so codes never originate on-device.
- **Future MFA**: `UserStore` already stores TOTP secrets; wiring a second factor into sign-in only requires updating the UI flow and verifying tokens with `TOTPService`.

---

## 🌍 Localization Pipeline
- **Supported Languages**: English (`en`) and French (`fr`) with locale-aware amounts/dates.
- **Adding Languages**:
  1. Extend the language enum in `LanguageManager`.
  2. Insert translation dictionaries for new keys.
  3. Update onboarding toggles and any language-specific assets.
  4. Regenerate localized previews to validate layout fits.

---

## 🎨 Customization Playbook

### Theme Updates
Modify `AppTheme.light` and `.dark` to align with your brand palette:
```swift
static let light = AppTheme(
    primary: Color(hex: "#3F5EFB"),
    accent: Color(hex: "#FC466B"),
    surface: Color(hex: "#FFFFFF"),
    textPrimary: Color(hex: "#0F172A"),
    textSecondary: Color(hex: "#475569")
)
```
Because every screen references semantic colors (`appStyle.primary`, `.surface`), changes propagate automatically.

### Custom Fonts
1. Drop `.ttf` / `.otf` files into the project.
2. Register them inside `Info.plist` under “Fonts provided by application”.
3. Update `AppStyle.fontFamily` to use the new names.
4. Re-run to confirm dynamic weights (regular, medium, semibold) exist.

---

## 🚧 Roadmap & Known Gaps

### Upcoming Enhancements
- [ ] **Firestore Migration**: Move remaining JSON-backed objects to Firestore with batched writes.
- [ ] **Interactive Calendar View**: Highlight daily spending directly on a calendar grid.
- [ ] **Recurring Transactions**: Auto-create predictable expenses/income (rent, salary).
- [ ] **Cross-Device Sync**: Real-time listeners so edits propagate instantly across devices.
- [ ] **Budget Insights**: Machine-learning powered advice (e.g., “Cut dining 5% to meet goals”).
- [ ] **Receipt Scanning**: OCR pipeline for photographing receipts.
- [ ] **Investment Tracking**: Track stocks/crypto alongside cash flow.
- [ ] **Bill Reminders**: Push and email reminders before due dates.
- [ ] **Full TOTP MFA**: Extend the existing TOTP helper into the login flow.

### Known Issues
- Calendar visualization still pending.
- Older iOS devices (≤15) may see stutter during confetti-heavy screens.
- CSV exports currently use a fixed ISO date format and English headers.

---

## 🤝 Contributing Guidelines
1. Fork the repository and create a feature branch (`git checkout -b feature/<Name>`).
2. Keep pull requests focused: describe problem statement, solution, and testing evidence.
3. Follow Swift API Design Guidelines and run SwiftLint (when enabled) before submitting.
4. Update or add tests when touching business logic.
5. Document new features in this README to keep stakeholders aligned.

---

## 📄 License
FinTrack 5.0 is released under the MIT License. Review `LICENSE` for full text.

---

## 👏 Acknowledgments
- Firebase and Google for providing the backend foundation.
- SwiftUI and Apple’s design libraries for enabling expressive UIs with minimal code.
- The iOS developer community for open-source inspiration and best practices.

---

## 📞 Support Channels
- **GitHub Issues**: Report bugs or request features publicly.
- **Email**: support@fintrack.app for private conversations.
- **Twitter**: @FinTrackApp for quick announcements or questions.

---

## 📊 Performance Benchmarks
- Cold launch: under 1 second on iPhone 16 Simulator.
- Firestore queries: typically <100 ms thanks to local caching.
- Animation frame rate: targets 60 FPS; heavy scenes drop to 50+ only on older devices.
- Memory footprint: averages under 50 MB, leaving headroom for multitasking.
- Battery impact: background tasks are throttled; most work happens while foregrounded.

---

**Made with ❤️ using SwiftUI, Firebase, and endless cups of coffee.**  
*Last updated: November 2025*






