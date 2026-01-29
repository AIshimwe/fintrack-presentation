//
//  UserStore.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import Foundation

final class UserStore {
    static let shared = UserStore()

    private init() {
        ensureSeedFileIfNeeded()
    }

    private let usersFileName = "users.json"
    private let otpFileName = "otp_store.json"
    private let totpKeyPrefix = "fintrack_totp_secret_"
    private let totpFallbackPrefix = "fintrack_totp_fallback_"

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var usersURL: URL {
        documentsURL.appendingPathComponent(usersFileName)
    }
    private var otpURL: URL {
        documentsURL.appendingPathComponent(otpFileName)
    }

    private lazy var decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private lazy var encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes, .sortedKeys]
        return e
    }()

    private func ensureSeedFileIfNeeded() {
        if !FileManager.default.fileExists(atPath: usersURL.path) {
            do {
                // Start with no users by default
                let data = try encoder.encode([AppUser]())
                try data.write(to: usersURL, options: .atomic)
            } catch {
                // ignore
            }
        }
        
        if !FileManager.default.fileExists(atPath: otpURL.path) {
            do {
                let data = try encoder.encode([String: OTPData]())
                try data.write(to: otpURL, options: .atomic)
            } catch {
                // ignore
            }
        }
    }

    func loadUsers() -> [AppUser] {
        ensureSeedFileIfNeeded()
        do {
            let data = try Data(contentsOf: usersURL)
            return try decoder.decode([AppUser].self, from: data)
        } catch {
            return []
        }
    }

    func saveUsers(_ users: [AppUser]) throws {
        let data = try encoder.encode(users)
        try data.write(to: usersURL, options: .atomic)
    }

    // MARK: - Profiles
    func upsertUser(_ user: AppUser) throws {
        var all = loadUsers()
        if let idx = all.firstIndex(where: { $0.email == user.email }) {
            all[idx] = user
        } else {
            all.append(user)
        }
        try saveUsers(all)
    }
    func userByEmail(_ email: String) -> AppUser? {
        loadUsers().first { $0.email == email }
    }
    
    // MARK: - OTP Management
    
    struct OTPData: Codable {
        let otp: String
        let email: String
        let createdAt: Date
        let expiresAt: Date
        let attempts: Int
    }
    
    @discardableResult
    func generateAndSendOTP(for email: String) async -> Bool {
        if FirebaseOTPService.shared.isRemoteConfigured {
            do {
                try await FirebaseOTPService.shared.requestOTP(email: email)
                print("✅ UserStore: Firebase backend dispatched OTP to \(email)")
                return true
            } catch {
                print("❌ UserStore: Firebase OTP request failed (\(error.localizedDescription)). Falling back to local OTP.")
            }
        }
        return generateAndSendLocalOTP(for: email)
    }
    
    // MARK: - Backend Simulation
    
    private func sendOTPToBackend(email: String, otp: String) {
        print("📧 UserStore: sendOTPToBackend called for \(email)")
        print("📧 UserStore: OTP to send: \(otp)")
        
        // Use EmailService to send OTP
        Task {
            print("📧 UserStore: Starting async email send task")
            do {
                print("📧 UserStore: Calling EmailService.shared.sendOTPEmail")
                try await EmailService.shared.sendOTPEmail(to: email, otp: otp)
                print("✅ UserStore: OTP sent successfully to \(email)")
            } catch {
                print("❌ UserStore: Failed to send OTP: \(error)")
                print("❌ UserStore: Error details: \(error.localizedDescription)")
            }
        }
        print("📧 UserStore: Async task started")
    }
    
    func verifyOTP(email: String, otp: String) async -> Bool {
        if FirebaseOTPService.shared.isRemoteConfigured {
            do {
                let success = try await FirebaseOTPService.shared.verifyOTP(email: email, code: otp)
                if success {
                    return true
                } else {
                    print("⚠️ UserStore: Firebase backend rejected OTP for \(email)")
                    return false
                }
            } catch {
                print("❌ UserStore: Firebase OTP verification failed (\(error.localizedDescription)). Trying local store.")
            }
        }
        return verifyLocalOTP(email: email, otp: otp)
    }
    
    func getOTPExpirationTime(for email: String) -> Date? {
        let otps = loadOTPs()
        return otps[email]?.expiresAt
    }

    // MARK: - TOTP Management
    func saveTOTPSecret(_ secret: String, for user: AppUser) {
        let key = totpKeyPrefix + user.email
        guard let data = secret.data(using: .utf8) else { return }
        do {
            try KeychainService.shared.save(key: key, data: data)
            UserDefaults.standard.set(secret, forKey: totpFallbackPrefix + user.email)
            updateHasTOTP(true, for: user.email)
        } catch {
            UserDefaults.standard.set(secret, forKey: totpFallbackPrefix + user.email)
            updateHasTOTP(true, for: user.email)
        }
    }

    func deleteTOTPSecret(for user: AppUser) {
        let key = totpKeyPrefix + user.email
        try? KeychainService.shared.delete(key: key)
        UserDefaults.standard.removeObject(forKey: totpFallbackPrefix + user.email)
        updateHasTOTP(false, for: user.email)
    }

    func isTOTPEnabled(for user: AppUser) -> Bool {
        let key = totpKeyPrefix + user.email
        if let data = try? KeychainService.shared.load(key: key), !data.isEmpty {
            return true
        }
        if UserDefaults.standard.string(forKey: totpFallbackPrefix + user.email) != nil {
            return true
        }
        return false
    }

    func totpSecret(for user: AppUser) -> String? {
        let key = totpKeyPrefix + user.email
        if
            let data = try? KeychainService.shared.load(key: key),
            let secret = String(data: data, encoding: .utf8)
        {
            return secret
        }
        return UserDefaults.standard.string(forKey: totpFallbackPrefix + user.email)
    }

    func verifyTOTP(for user: AppUser, code: String) -> Bool {
        guard let secret = totpSecret(for: user) else { return false }
        return TOTPService.shared.verifyTOTP(secretBase32: secret, code: code)
    }
    
    private func updateHasTOTP(_ enabled: Bool, for email: String) {
        var users = loadUsers()
        if let idx = users.firstIndex(where: { $0.email == email }) {
            users[idx].hasTOTP = enabled
            try? saveUsers(users)
        }
    }

    // MARK: - Resets
    func resetUsersAndMFA() {
        // capture existing emails to clear TOTP secrets
        let existingUsers = loadUsers()
        for user in existingUsers {
            let key = totpKeyPrefix + user.email
            try? KeychainService.shared.delete(key: key)
        }
        // clear users and OTPs
        do {
            try saveUsers([])
        } catch {
            print("Failed to clear users: \(error)")
        }
        saveOTPs([:])
        // clear fallbacks
        for user in existingUsers {
            UserDefaults.standard.removeObject(forKey: totpFallbackPrefix + user.email)
        }
    }
    
    private func generateAndSendLocalOTP(for email: String) -> Bool {
        print("📧 UserStore: Generating local OTP for \(email)")
        let otp = String(format: "%06d", Int.random(in: 100000...999999))
        print("🔐 ========================================")
        print("🔐 VERIFICATION CODE FOR \(email): \(otp)")
        print("🔐 ========================================")
        let now = Date()
        let expiresAt = now.addingTimeInterval(300)
        let otpData = OTPData(
            otp: otp,
            email: email,
            createdAt: now,
            expiresAt: expiresAt,
            attempts: 0
        )
        var otps = loadOTPs()
        otps[email] = otpData
        saveOTPs(otps)
        sendOTPToBackend(email: email, otp: otp)
        return true
    }
    
    private func verifyLocalOTP(email: String, otp: String) -> Bool {
        let otps = loadOTPs()
        guard let otpData = otps[email] else { return false }
        if Date() > otpData.expiresAt || otpData.attempts >= 3 {
            return false
        }
        if otpData.otp == otp {
            var updatedOtps = otps
            updatedOtps.removeValue(forKey: email)
            saveOTPs(updatedOtps)
            return true
        } else {
            var updatedOtps = otps
            let updatedOTPData = OTPData(
                otp: otpData.otp,
                email: otpData.email,
                createdAt: otpData.createdAt,
                expiresAt: otpData.expiresAt,
                attempts: otpData.attempts + 1
            )
            updatedOtps[email] = updatedOTPData
            saveOTPs(updatedOtps)
            return false
        }
    }
    
    private func loadOTPs() -> [String: OTPData] {
        do {
            let data = try Data(contentsOf: otpURL)
            return try decoder.decode([String: OTPData].self, from: data)
        } catch {
            return [:]
        }
    }
    
    private func saveOTPs(_ otps: [String: OTPData]) {
        do {
            let data = try encoder.encode(otps)
            try data.write(to: otpURL, options: .atomic)
        } catch {
            print("Failed to save OTPs: \(error)")
        }
    }
}
