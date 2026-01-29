//
//  FirebaseAuthManager.swift
//  FinTrack
//
//  Provides a thin wrapper around FirebaseAuth for email/password auth
//  with simple error mapping and an auth state listener.
//
//  NOTE: Add Firebase packages to Xcode to enable authentication.
//  See FIREBASE_PACKAGE_SETUP.md for instructions.
//

import Foundation
#if canImport(FirebaseCore)
import FirebaseCore
#endif
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

#if canImport(FirebaseAuth)

enum AuthError: LocalizedError {
    case invalidEmail
    case userNotFound
    case wrongPassword
    case weakPassword
    case emailAlreadyInUse
    case requiresRecentLogin
    case operationNotAllowed
    case appNotAuthorized
    case internalError
    case network
    case unknown(String)
    case multiFactorRequired(resolver: MultiFactorResolver)

    var errorDescription: String? {
        switch self {
        case .invalidEmail: return "Enter a valid email"
        case .userNotFound: return "No account found for this email"
        case .wrongPassword: return "Incorrect email or password"
        case .weakPassword: return "Password must be at least 6 characters"
        case .emailAlreadyInUse: return "Email already registered"
        case .requiresRecentLogin: return "Please re-login to perform this action"
        case .operationNotAllowed: return "Email/Password sign-in is disabled in Firebase. Enable it in Authentication → Sign-in method."
        case .appNotAuthorized: return "App not authorized for Firebase project (bundle ID/API key mismatch)."
        case .internalError: return "Service error. Please try again."
        case .network: return "Network error. Please try again"
        case .unknown(let message): return message
        case .multiFactorRequired:
            return "Additional verification required. Please complete multi-factor authentication."
        }
    }
}

struct AuthSession: Equatable {
    let uid: String
    let email: String?
    let displayName: String?
}

final class FirebaseAuthManager {
    static let shared = FirebaseAuthManager()

    private init() {
        // Ensure Firebase is configured before any Auth operations
        #if canImport(FirebaseCore)
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
            print("🔥 FirebaseAuthManager: Firebase configured")
        }
        #endif
    }

    func addAuthStateListener(_ onChange: @escaping (AuthSession?) -> Void) -> Any {
        return Auth.auth().addStateDidChangeListener { _, user in
            if let user = user {
                onChange(AuthSession(uid: user.uid, email: user.email, displayName: user.displayName))
            } else {
                onChange(nil)
            }
        }
    }

    func removeAuthStateListener(_ handle: Any) {
        if let handle = handle as? AuthStateDidChangeListenerHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    func signUp(email: String, password: String, displayName: String?, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
                return
            }
            guard let user = result?.user else {
                completion(.failure(.unknown("Sign up failed")))
                return
            }
            if let name = displayName, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let changeRequest = user.createProfileChangeRequest()
                changeRequest.displayName = name
                changeRequest.commitChanges { commitError in
                    if let commitError = commitError {
                        // Do not fail the signup for display name issues
                        print("[Auth] Failed to set display name: \(commitError)")
                    }
                    completion(.success(AuthSession(uid: user.uid, email: user.email, displayName: user.displayName)))
                }
            } else {
                completion(.success(AuthSession(uid: user.uid, email: user.email, displayName: user.displayName)))
            }
        }
    }

    func signIn(email: String, password: String, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            if let error = error {
                let nsError = error as NSError
                print("🔐 FirebaseAuthManager: Error domain: \(nsError.domain), code: \(nsError.code)")
                print("🔐 FirebaseAuthManager: Error userInfo: \(nsError.userInfo)")
                
                // Check for MFA error - try multiple approaches
                var resolver: MultiFactorResolver?
                
                // Method 1: Check error code
                if let authErrorCode = AuthErrorCode(_bridgedNSError: nsError),
                   authErrorCode.code == .secondFactorRequired {
                    print("🔐 FirebaseAuthManager: Detected secondFactorRequired via error code")
                    resolver = nsError.userInfo[AuthErrorUserInfoMultiFactorResolverKey] as? MultiFactorResolver
                }
                
                // Method 2: Check error message (fallback)
                if resolver == nil && (nsError.localizedDescription.contains("second factor") || 
                                       nsError.localizedDescription.contains("multi-factor") ||
                                       nsError.localizedDescription.contains("MFA")) {
                    print("🔐 FirebaseAuthManager: Detected MFA via error message, searching for resolver")
                    // Try to find resolver in userInfo
                    for (key, value) in nsError.userInfo {
                        if let mfaResolver = value as? MultiFactorResolver {
                            print("🔐 FirebaseAuthManager: Found resolver with key: \(key)")
                            resolver = mfaResolver
                            break
                        }
                    }
                }
                
                // Method 3: Try to get resolver from NSError userInfo with different keys
                if resolver == nil {
                    // Try common Firebase error userInfo keys
                    let possibleKeys = [
                        AuthErrorUserInfoMultiFactorResolverKey,
                        "FIRAuthErrorUserInfoMultiFactorResolverKey",
                        "MultiFactorResolver"
                    ]
                    for key in possibleKeys {
                        if let mfaResolver = nsError.userInfo[key] as? MultiFactorResolver {
                            print("🔐 FirebaseAuthManager: Found resolver with key: \(key)")
                            resolver = mfaResolver
                            break
                        }
                    }
                }
                
                if let resolver = resolver {
                    print("🔐 FirebaseAuthManager: Resolver found, returning multiFactorRequired error")
                    completion(.failure(.multiFactorRequired(resolver: resolver)))
                    return
                } else {
                    print("🔐 FirebaseAuthManager: No resolver found, mapping as regular error")
                }
                
                completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
                return
            }
            guard let user = result?.user else {
                completion(.failure(.unknown("Login failed")))
                return
            }
            completion(.success(AuthSession(uid: user.uid, email: user.email, displayName: user.displayName)))
        }
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    private func mapError(_ error: Error) -> AuthError {
        let nsError = error as NSError
        print("🔐 FirebaseAuthManager.mapError: domain=\(nsError.domain), code=\(nsError.code)")
        print("🔐 FirebaseAuthManager.mapError: userInfo keys=\(nsError.userInfo.keys)")
        
        // Check for secondFactorRequired by error code value (17014)
        // This is a fallback in case AuthErrorCode bridging doesn't work
        if nsError.code == 17014 || nsError.domain.contains("FIRAuthErrorDomain") {
            print("🔐 FirebaseAuthManager.mapError: Checking for MFA resolver (code 17014 or FIRAuthErrorDomain)")
            // Try to find resolver in userInfo
            for (key, value) in nsError.userInfo {
                print("🔐 FirebaseAuthManager.mapError: Checking key '\(key)' type: \(type(of: value))")
                if let resolver = value as? MultiFactorResolver {
                    print("🔐 FirebaseAuthManager.mapError: Found MultiFactorResolver!")
                    return .multiFactorRequired(resolver: resolver)
                }
            }
        }
        
        guard let code = AuthErrorCode(_bridgedNSError: nsError)?.code else {
            // Check error message as last resort
            let errorMsg = nsError.localizedDescription.lowercased()
            if errorMsg.contains("second factor") || errorMsg.contains("multi-factor") || errorMsg.contains("mfa") {
                print("🔐 FirebaseAuthManager.mapError: MFA detected via message, but no resolver found")
            }
            return .unknown(nsError.localizedDescription)
        }
        // Debug log to help diagnose setup issues
        print("[Auth] Firebase error: code=\(code.rawValue) \(code), domain=\(nsError.domain), message=\(nsError.localizedDescription)")
        switch code {
        case .invalidEmail: return .invalidEmail
        case .userNotFound: return .userNotFound
        case .wrongPassword: return .wrongPassword
        case .invalidCredential: return .wrongPassword // Treat invalid credentials as wrong password
        case .weakPassword: return .weakPassword
        case .emailAlreadyInUse: return .emailAlreadyInUse
        case .requiresRecentLogin: return .requiresRecentLogin
        case .operationNotAllowed: return .operationNotAllowed
        case .appNotAuthorized: return .appNotAuthorized
        case .internalError: return .internalError
        case .networkError: return .network
        case .secondFactorRequired:
            print("🔐 FirebaseAuthManager: secondFactorRequired error detected via switch")
            print("🔐 FirebaseAuthManager: Error userInfo keys: \(nsError.userInfo.keys)")
            if let resolver = nsError.userInfo[AuthErrorUserInfoMultiFactorResolverKey] as? MultiFactorResolver {
                print("🔐 FirebaseAuthManager: MultiFactorResolver extracted successfully")
                return .multiFactorRequired(resolver: resolver)
            } else {
                print("🔐 FirebaseAuthManager: Failed to extract MultiFactorResolver from userInfo")
                // Try alternative key
                for (key, value) in nsError.userInfo {
                    if let resolver = value as? MultiFactorResolver {
                        print("🔐 FirebaseAuthManager: Found resolver with key: \(key)")
                        return .multiFactorRequired(resolver: resolver)
                    }
                }
            }
            return .unknown(nsError.localizedDescription)
        default: return .unknown(nsError.localizedDescription)
        }
    }

    // MARK: - Profile updates
    func updateDisplayName(_ name: String, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(.failure(.userNotFound)); return
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { completion(.failure(.unknown("Name cannot be empty"))); return }
        let change = user.createProfileChangeRequest()
        change.displayName = trimmed
        change.commitChanges { [weak self] error in
            if let error = error {
                completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
                return
            }
            completion(.success(AuthSession(uid: user.uid, email: user.email, displayName: trimmed)))
        }
    }

    func updatePassword(currentPassword: String, newPassword: String, completion: @escaping (Result<Void, AuthError>) -> Void) {
        guard let user = Auth.auth().currentUser, let email = user.email else {
            completion(.failure(.userNotFound)); return
        }
        // Reauthenticate before password change
        let credential = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
        user.reauthenticate(with: credential) { [weak self] _, error in
            if let error = error {
                completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
                return
            }
            user.updatePassword(to: newPassword) { error in
                if let error = error {
                    completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
                } else {
                    completion(.success(()))
                }
            }
        }
    }

    // MARK: - Password reset
    func sendPasswordReset(email: String, completion: @escaping (Result<Void, AuthError>) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { [weak self] error in
            if let error = error {
                completion(.failure(self?.mapError(error) ?? .unknown(error.localizedDescription)))
            } else {
                completion(.success(()))
            }
        }
    }
}

#else
// Stub implementation when Firebase is not available
enum AuthError: LocalizedError {
    case firebaseNotInstalled
    
    var errorDescription: String? {
        "Firebase packages not installed. See FIREBASE_PACKAGE_SETUP.md"
    }
}

struct AuthSession: Equatable {
    let uid: String
    let email: String?
    let displayName: String?
}

final class FirebaseAuthManager {
    static let shared = FirebaseAuthManager()
    private init() {
        print("⚠️ FirebaseAuthManager: Firebase not installed. Authentication will not work.")
        print("📖 See FIREBASE_PACKAGE_SETUP.md to add Firebase packages.")
    }
    
    func addAuthStateListener(_ onChange: @escaping (AuthSession?) -> Void) -> Any {
        onChange(nil)
        return NSObject()
    }
    
    func removeAuthStateListener(_ handle: Any) { }
    
    func signUp(email: String, password: String, displayName: String?, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        completion(.failure(.firebaseNotInstalled))
    }
    
    func signIn(email: String, password: String, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        completion(.failure(.firebaseNotInstalled))
    }
    
    func signOut() throws {
        throw AuthError.firebaseNotInstalled
    }
    
    func updateDisplayName(_ name: String, completion: @escaping (Result<AuthSession, AuthError>) -> Void) {
        completion(.failure(.firebaseNotInstalled))
    }
    
    func updatePassword(currentPassword: String, newPassword: String, completion: @escaping (Result<Void, AuthError>) -> Void) {
        completion(.failure(.firebaseNotInstalled))
    }
    
    func sendPasswordReset(email: String, completion: @escaping (Result<Void, AuthError>) -> Void) {
        completion(.failure(.firebaseNotInstalled))
    }
}
#endif


