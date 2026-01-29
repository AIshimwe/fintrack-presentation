//
//  AuthViewModel.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import Foundation
import SwiftUI
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

@MainActor
class AuthViewModel: ObservableObject {
    // Firebase-backed session
    @Published var session: AuthSession? = nil
    @Published var pendingSession: AuthSession? = nil
    @Published var isLoggedIn = false
    @Published var authError: String = ""
    @Published var prefersDarkMode: Bool = false
    
    // Role and profile
    @Published var profile: AppUser? = nil
    @Published var isLoading: Bool = false
    @Published var signupSuccessMessage: String? = nil
    
    // Custom OTP / TOTP MFA state
    @Published var pendingEmail: String = ""
    @Published var pendingMFAMode: MFAMode? = nil
    @Published var showMFAVerification: Bool = false
    @Published var mfaInProgress: Bool = false
    
    // Firebase phone-based MFA state
    #if canImport(FirebaseAuth)
    @Published var firebaseMFAState: FirebaseMFAState? = nil
    @Published var firebaseMFAError: String = ""
    @Published var showFirebaseMFA: Bool = false
    @Published var isSendingFirebaseCode: Bool = false
    @Published var isVerifyingFirebaseCode: Bool = false
    #endif

    private var authListenerHandle: Any?
    private let auth = FirebaseAuthManager.shared
    private let userStore = UserStore.shared
    private let firestoreService = FirestoreService.shared
    private let keychain = KeychainService.shared
    private var suppressAutoLogin = false
    private let pendingMFAKey = "pending_mfa_required"
    
    // MARK: - Init
    
    init() {
        loadCachedAuthSession()
        loadDarkModePreference()
        // Note: observeAuthState() will be called explicitly after Firebase is configured
    }
    
    // MARK: - Notifications
    
    private func postUserChangeNotification(email: String?, uid: String?, householdId: String?) {
        let sanitized = email?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        NotificationCenter.default.post(
            name: .authUserDidChange,
            object: nil,
            userInfo: ["email": sanitized, "uid": uid ?? "", "householdId": householdId ?? ""]
        )
    }
    
    // MARK: - Session Handling
    
    private func handleAuthenticatedSession(_ session: AuthSession) {
        self.session = session
        self.isLoggedIn = true
        self.authError = ""
        self.cacheAuthSession(session)
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        
        if let email = session.email, let profile = self.userStore.userByEmail(email) {
            self.profile = profile
            CurrencyManager.shared.currencyCode = profile.preferredCurrencyCode
        }
        if let email = session.email {
            NotificationService.shared.settings.emailAddress = email
            NotificationService.shared.saveSettings()
        }
        ensureFirestoreProfile(session)
    }

    private func ensureFirestoreProfile(_ session: AuthSession) {
        guard let email = session.email else { return }
        Task {
            do {
                let existing = try await firestoreService.getUserProfile(uid: session.uid)
                let householdId = try await resolveHouseholdId(for: session, existingProfile: existing, email: email)
                UserDefaults.standard.set(householdId, forKey: "currentHouseholdId")
                let role = try await firestoreService.ensureHouseholdMembership(householdId: householdId, uid: session.uid)
                UserDefaults.standard.set(role, forKey: "currentHouseholdRole")
                postUserChangeNotification(email: session.email, uid: session.uid, householdId: householdId)
            } catch {
                print("❌ AuthViewModel: Failed to ensure Firestore profile: \(error)")
            }
        }
    }

    private func resolveHouseholdId(for session: AuthSession, existingProfile: FirestoreUserProfile?, email: String) async throws -> String {
        if let existingId = existingProfile?.defaultHouseholdId, !existingId.isEmpty {
            return existingId
        }
        let displayName = session.displayName ?? ""
        let householdId = try await firestoreService.createHousehold(
            ownerUid: session.uid,
            name: displayName.isEmpty ? "My Household" : "\(displayName)'s Household"
        )
        try await firestoreService.addHouseholdMember(householdId: householdId, uid: session.uid, role: "admin")
        if existingProfile == nil {
            try await firestoreService.createUserProfile(
                uid: session.uid,
                email: email,
                displayName: displayName,
                currency: CurrencyManager.shared.currencyCode,
                defaultHouseholdId: householdId
            )
        } else {
            try await firestoreService.updateUserProfile(uid: session.uid, updates: ["defaultHouseholdId": householdId])
        }
        return householdId
    }

    func refreshHouseholdContext() {
        guard let session else { return }
        Task {
            do {
                let profile = try await firestoreService.getUserProfile(uid: session.uid)
                let email = session.email ?? ""
                let householdId = try await resolveHouseholdId(for: session, existingProfile: profile, email: email)
                UserDefaults.standard.set(householdId, forKey: "currentHouseholdId")
                let role = try await firestoreService.ensureHouseholdMembership(householdId: householdId, uid: session.uid)
                UserDefaults.standard.set(role, forKey: "currentHouseholdRole")
                postUserChangeNotification(email: session.email, uid: session.uid, householdId: householdId)
            } catch {
                print("❌ AuthViewModel: Failed to refresh household context: \(error)")
            }
        }
    }
    
    // MARK: - Cached Session
    
    private func loadCachedAuthSession() {
        do {
            if let uid = try keychain.loadString(key: "cached_auth_uid") {
                print("📱 Found cached auth session for uid: \(uid)")
            }
        } catch {
            print("📱 No cached auth session found or error: \(error)")
        }
    }
    
    private func cacheAuthSession(_ session: AuthSession) {
        do {
            try keychain.save(key: "cached_auth_uid", value: session.uid)
            if let email = session.email {
                try keychain.save(key: "cached_auth_email", value: email)
            }
            UserDefaults.standard.set(Date(), forKey: "lastAuthCheck")
        } catch {
            print("📱 Failed to cache auth session: \(error)")
        }
    }
    
    private func clearCachedAuthSession() {
        do {
            try keychain.delete(key: "cached_auth_uid")
            try keychain.delete(key: "cached_auth_email")
            UserDefaults.standard.removeObject(forKey: "lastAuthCheck")
        } catch {
            print("📱 Failed to clear cached auth session: \(error)")
        }
    }
    
    // MARK: - Login & Signup
    
    func login(email: String, password: String) {
        isLoading = true
        authError = ""
        let normalized = normalizeEmail(email)
        guard isValidEmail(normalized) else {
            authError = "Enter a valid email"
            isLoggedIn = false
            isLoading = false
            return
        }
        guard !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            authError = "Password is required"
            isLoggedIn = false
            isLoading = false
            return
        }
        auth.signIn(email: normalized, password: password) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let session):
                    self.authError = ""
                    if let email = session.email,
                       let user = self.userStore.userByEmail(email),
                       self.userStore.isTOTPEnabled(for: user) {
                        self.pendingSession = session
                        self.pendingEmail = email
                        self.pendingMFAMode = .totp(email: email)
                        self.mfaInProgress = true
                        UserDefaults.standard.set(true, forKey: self.pendingMFAKey)
                        self.showMFAVerification = true
                        self.isLoggedIn = false
                    } else {
                        self.handleAuthenticatedSession(session)
                    }
                case .failure(let error):
                    self.isLoggedIn = false
                    #if canImport(FirebaseAuth)
                    if case let .multiFactorRequired(resolver) = error {
                        print("🔐 AuthViewModel: Firebase MFA required – presenting FirebaseMFAVerificationView")
                        let hints = resolver.hints
                        self.firebaseMFAState = FirebaseMFAState(
                            resolver: resolver,
                            hints: hints,
                            selectedHintIndex: 0
                        )
                        self.firebaseMFAError = ""
                        self.showFirebaseMFA = true
                    } else {
                        self.authError = error.localizedDescription
                    }
                    #else
                    self.authError = error.localizedDescription
                    #endif
                }
                self.isLoading = false
            }
        }
    }
    
    func signup(fullName: String, email: String, phoneNumber: String, password: String, householdMode: SignupHouseholdMode, householdCode: String?) {
        isLoading = true
        authError = ""
        signupSuccessMessage = nil
        suppressAutoLogin = true
        
        let normalized = normalizeEmail(email)
        let normalizedPhone = phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            authError = "Full name is required"
            isLoading = false
            return
        }
        guard isValidEmail(normalized) else {
            authError = "Enter a valid email"
            isLoading = false
            return
        }
        let validation = PasswordPolicy.evaluate(password: password, email: normalized)
        guard validation.isValid else {
            authError = "Password must meet all security requirements."
            isLoading = false
            return
        }
        guard !normalizedPhone.isEmpty else {
            authError = "Phone number is required"
            isLoading = false
            return
        }
        
        auth.signUp(email: normalized, password: password, displayName: fullName.trimmingCharacters(in: .whitespacesAndNewlines)) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let session):
                    self.authError = ""
                    let email = session.email ?? normalized
                    self.suppressAutoLogin = true
                    
                    // Ensure a profile exists for the new user
                    var profile = self.userStore.userByEmail(email)
                    if profile == nil {
                        profile = AppUser(
                            id: UUID(),
                            fullName: session.displayName ?? fullName.trimmingCharacters(in: .whitespacesAndNewlines),
                            email: email,
                            password: "",
                            phoneNumber: normalizedPhone,
                            hasTOTP: false,
                            role: .user
                        )
                        if let profile = profile {
                            try? self.userStore.upsertUser(profile)
                        }
                    } else if var existing = profile {
                        existing.phoneNumber = normalizedPhone
                        try? self.userStore.upsertUser(existing)
                    }
                    
                    #if canImport(FirebaseAuth)
                    Auth.auth().currentUser?.sendEmailVerification(completion: { error in
                        if let error = error {
                            print("📧 Verification email failed: \(error.localizedDescription)")
                        } else {
                            print("📧 Verification email sent to \(email)")
                        }
                    })
                    #endif
                    
                    Task {
                        do {
                            let householdId: String
                            switch householdMode {
                            case .create:
                                householdId = try await self.firestoreService.createHousehold(
                                    ownerUid: session.uid,
                                    name: "\(fullName)'s Household"
                                )
                                try await self.firestoreService.addHouseholdMember(
                                    householdId: householdId,
                                    uid: session.uid,
                                    role: "admin"
                                )
                                UserDefaults.standard.set("admin", forKey: "currentHouseholdRole")
                            case .join:
                                let code = householdCode?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                                guard !code.isEmpty else {
                                    throw NSError(domain: "AuthViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Household code is required"])
                                }
                                householdId = code
                                let exists = try await self.firestoreService.getHouseholdById(householdId) != nil
                                guard exists else {
                                    throw NSError(domain: "AuthViewModel", code: -1, userInfo: [NSLocalizedDescriptionKey: "Household code not found"])
                                }
                                try await self.firestoreService.addHouseholdMember(
                                    householdId: householdId,
                                    uid: session.uid,
                                    role: "member"
                                )
                                UserDefaults.standard.set("member", forKey: "currentHouseholdRole")
                            }
                            
                            try await self.firestoreService.createUserProfile(
                                uid: session.uid,
                                email: email,
                                displayName: session.displayName ?? fullName.trimmingCharacters(in: .whitespacesAndNewlines),
                                currency: CurrencyManager.shared.currencyCode,
                                defaultHouseholdId: householdId
                            )
                            
                            UserDefaults.standard.set(householdId, forKey: "currentHouseholdId")
                            self.signupSuccessMessage = "Account created! We sent a verification email to \(email). Verify, then sign in with your credentials."
                            self.isLoggedIn = false
                            self.session = nil
                            self.profile = nil
                            self.clearCachedAuthSession()
                            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
                            self.postUserChangeNotification(email: nil, uid: nil, householdId: nil)
                            try? self.auth.signOut()
                        } catch {
                            self.authError = error.localizedDescription
                            self.isLoggedIn = false
                            self.suppressAutoLogin = false
                        }
                    }
                case .failure(let error):
                    self.isLoggedIn = false
                    self.authError = error.localizedDescription
                    self.suppressAutoLogin = false
                }
                self.isLoading = false
            }
        }
    }
    
    func logout() {
        do {
            try auth.signOut()
            profile = nil
            clearCachedAuthSession()
            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
            UserDefaults.standard.removeObject(forKey: "currentHouseholdId")
            UserDefaults.standard.removeObject(forKey: "currentHouseholdRole")
            postUserChangeNotification(email: nil, uid: nil, householdId: nil)
        } catch {
            authError = error.localizedDescription
        }
    }
    
    // MARK: - Role & Profile
    
    var isAdmin: Bool { profile?.role == .admin }
    
    func updatePreferredCurrency(_ code: String) {
        CurrencyManager.shared.currencyCode = code
        guard var p = profile else { return }
        p.preferredCurrencyCode = code
        profile = p
        try? userStore.upsertUser(p)
    }
    
    func updateProfileImage(filename: String?) {
        guard var p = profile else { return }
        p.profileImageFilename = filename
        profile = p
        try? userStore.upsertUser(p)
    }
    
    func updateFullName(_ newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        auth.updateDisplayName(trimmed) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let session):
                    self.session = session
                    self.authError = ""
                case .failure(let error):
                    self.authError = error.localizedDescription
                }
                self.isLoading = false
            }
        }
    }
    
    func updatePassword(currentPassword: String, newPassword: String) -> Bool {
        guard newPassword.count >= 6 else {
            authError = "Password must be at least 6 characters"
            return false
        }
        isLoading = true
        var success = false
        let semaphore = DispatchSemaphore(value: 0)
        auth.updatePassword(currentPassword: currentPassword, newPassword: newPassword) { [weak self] result in
            defer { semaphore.signal() }
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self.authError = ""
                    success = true
                case .failure(let error):
                    self.authError = error.localizedDescription
                }
                self.isLoading = false
            }
        }
        semaphore.wait()
        return success
    }
    
    // MARK: - Dark Mode
    
    func toggleDarkMode() {
        let oldValue = prefersDarkMode
        prefersDarkMode.toggle()
        print("🌙 AuthViewModel: Dark mode changed from \(oldValue) to \(prefersDarkMode)")
        saveDarkModePreference()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func setDarkMode(_ enabled: Bool) {
        guard prefersDarkMode != enabled else { return }
        prefersDarkMode = enabled
        saveDarkModePreference()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    private func saveDarkModePreference() {
        UserDefaults.standard.set(prefersDarkMode, forKey: "prefersDarkMode")
    }
    
    private func loadDarkModePreference() {
        prefersDarkMode = UserDefaults.standard.bool(forKey: "prefersDarkMode")
    }
    
    // MARK: - Auth State Listener
    
    func observeAuthState() {
        authListenerHandle = auth.addAuthStateListener { [weak self] session in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let session = session {
                    if self.suppressAutoLogin {
                        self.pendingSession = nil
                        self.mfaInProgress = false
                        UserDefaults.standard.set(false, forKey: self.pendingMFAKey)
                        self.session = nil
                        self.isLoggedIn = false
                        return
                    }
                    let pendingFlag = self.mfaInProgress || UserDefaults.standard.bool(forKey: self.pendingMFAKey)
                    if pendingFlag {
                        self.pendingSession = session
                        if self.pendingEmail.isEmpty, let email = session.email {
                            self.pendingEmail = email
                        }
                        self.isLoggedIn = false
                        self.showMFAVerification = true
                        return
                    }
                    
                    self.mfaInProgress = false
                    self.pendingSession = nil
                    UserDefaults.standard.set(false, forKey: self.pendingMFAKey)
                    self.handleAuthenticatedSession(session)
                } else {
                    self.suppressAutoLogin = false
                    self.pendingSession = nil
                    self.mfaInProgress = false
                    self.session = nil
                    self.isLoggedIn = false
                    self.clearCachedAuthSession()
                    UserDefaults.standard.removeObject(forKey: "currentHouseholdId")
                    UserDefaults.standard.removeObject(forKey: "currentHouseholdRole")
                    self.postUserChangeNotification(email: nil, uid: nil, householdId: nil)
                }
            }
        }
    }
    
    // MARK: - Custom OTP / TOTP MFA
    
    /// Called from MFA sheet to verify a 6-digit code.
    func verifyOTP(code: String, isPasswordReset: Bool) async -> Bool {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count == 6 else { return false }
        
        let email: String
        if !pendingEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            email = pendingEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        } else if let sEmail = session?.email, !sEmail.isEmpty {
            email = sEmail
        } else if let pEmail = profile?.email, !pEmail.isEmpty {
            email = pEmail
        } else {
            print("🔐 AuthViewModel.verifyOTP: No email available for OTP verification")
            return false
        }
        
        mfaInProgress = true
        let success: Bool
        if let mode = pendingMFAMode {
            switch mode {
            case .totp:
                if let user = userStore.userByEmail(email) {
                    success = userStore.verifyTOTP(for: user, code: trimmed)
                } else {
                    success = false
                }
            case .email:
                success = await userStore.verifyOTP(email: email, otp: trimmed)
            }
        } else {
            success = await userStore.verifyOTP(email: email, otp: trimmed)
        }
        
        if success {
            print("🔐 AuthViewModel.verifyOTP: OTP verified for \(email)")
            UserDefaults.standard.set(false, forKey: pendingMFAKey)
            mfaInProgress = false
            showMFAVerification = false
            pendingMFAMode = nil
            
            if let pending = pendingSession {
                handleAuthenticatedSession(pending)
                pendingSession = nil
            } else if let current = session {
                handleAuthenticatedSession(current)
            }
            return true
        } else {
            print("❌ AuthViewModel.verifyOTP: OTP verification failed for \(email)")
            return false
        }
    }
    
    func resendOTP(email: String) {
        let targetEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetEmail.isEmpty else {
            print("📧 AuthViewModel.resendOTP: No email provided")
            return
        }
        Task {
            _ = await userStore.generateAndSendOTP(for: targetEmail)
        }
    }
    
    func cancelPendingMFA() {
        print("🔐 AuthViewModel: Cancelling pending MFA")
        mfaInProgress = false
        pendingSession = nil
        pendingMFAMode = nil
        showMFAVerification = false
        UserDefaults.standard.set(false, forKey: pendingMFAKey)
    }
    
    // MARK: - Firebase Phone MFA Helpers
    #if canImport(FirebaseAuth)
    func updateFirebaseSelectedHint(index: Int) {
        guard var state = firebaseMFAState else { return }
        state.selectedHintIndex = index
        firebaseMFAState = state
    }
    
    func sendFirebaseMFACode() {
        guard let state = firebaseMFAState else { return }
        guard let phoneInfo = state.selectedHint as? PhoneMultiFactorInfo else {
            firebaseMFAError = "Unsupported second-factor type."
            return
        }
        
        isSendingFirebaseCode = true
        firebaseMFAError = ""
        
        PhoneAuthProvider.provider().verifyPhoneNumber(phoneInfo.phoneNumber, uiDelegate: nil) { verificationID, error in
            DispatchQueue.main.async {
                self.isSendingFirebaseCode = false
                if let error = error {
                    self.firebaseMFAError = error.localizedDescription
                } else if let verificationID = verificationID {
                    UserDefaults.standard.set(verificationID, forKey: "firebase_mfa_verification_id")
                    print("🔐 AuthViewModel: Firebase MFA SMS sent")
                } else {
                    self.firebaseMFAError = "Failed to send verification code."
                }
            }
        }
    }
    
    func completeFirebaseSignIn(with code: String) {
        guard let state = firebaseMFAState else { return }
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 6 else { return }
        guard let verificationID = UserDefaults.standard.string(forKey: "firebase_mfa_verification_id") else {
            firebaseMFAError = "Missing verification ID. Please resend the code."
            return
        }
        
        isVerifyingFirebaseCode = true
        firebaseMFAError = ""
        
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: trimmed
        )
        let assertion = PhoneMultiFactorGenerator.assertion(with: credential)
        
        state.resolver.resolveSignIn(with: assertion) { result, error in
            DispatchQueue.main.async {
                self.isVerifyingFirebaseCode = false
                if let error = error {
                    self.firebaseMFAError = error.localizedDescription
                    print("❌ AuthViewModel.completeFirebaseSignIn: \(error.localizedDescription)")
                    return
                }
                guard let user = result?.user else {
                    self.firebaseMFAError = "Failed to complete sign-in."
                    return
                }
                let session = AuthSession(uid: user.uid, email: user.email, displayName: user.displayName)
                self.firebaseMFAState = nil
                self.showFirebaseMFA = false
                self.handleAuthenticatedSession(session)
            }
        }
    }
    
    func cancelFirebaseMFA() {
        print("🔐 AuthViewModel: Cancelling Firebase MFA flow")
        isSendingFirebaseCode = false
        isVerifyingFirebaseCode = false
        firebaseMFAError = ""
        firebaseMFAState = nil
        showFirebaseMFA = false
    }
    #endif
    
    // MARK: - TOTP Management
    
    func finalizeTOTPEnrollment(secret: String) {
        guard let email = session?.email ?? profile?.email else {
            print("❌ AuthViewModel.finalizeTOTPEnrollment: No email available")
            return
        }
        
        guard let user = userStore.userByEmail(email) else {
            print("❌ AuthViewModel.finalizeTOTPEnrollment: User not found for email: \(email)")
            return
        }
        
        userStore.saveTOTPSecret(secret, for: user)
        
        // Update profile if it exists
        if var currentProfile = profile {
            currentProfile.hasTOTP = true
            profile = currentProfile
            try? userStore.upsertUser(currentProfile)
        } else if let updatedUser = userStore.userByEmail(email) {
            profile = updatedUser
        }
        
        print("✅ AuthViewModel.finalizeTOTPEnrollment: TOTP enabled for \(email)")
    }
    
    func disableTOTP() {
        guard let email = session?.email ?? profile?.email else {
            print("❌ AuthViewModel.disableTOTP: No email available")
            return
        }
        
        guard let user = userStore.userByEmail(email) else {
            print("❌ AuthViewModel.disableTOTP: User not found for email: \(email)")
            return
        }
        
        userStore.deleteTOTPSecret(for: user)
        
        // Update profile if it exists
        if var currentProfile = profile {
            currentProfile.hasTOTP = false
            profile = currentProfile
            try? userStore.upsertUser(currentProfile)
        } else if let updatedUser = userStore.userByEmail(email) {
            profile = updatedUser
        }
        
        print("✅ AuthViewModel.disableTOTP: TOTP disabled for \(email)")
    }
    
    // MARK: - Helpers
    
    private func normalizeEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
        return email.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }
    
    private func currentAppUser() -> AppUser? {
        if let profile { return profile }
        if let email = session?.email {
            return userStore.userByEmail(email)
        }
        return nil
    }
}

enum SignupHouseholdMode: String, CaseIterable {
    case create
    case join
}
