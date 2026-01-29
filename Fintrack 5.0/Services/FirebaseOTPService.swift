//
//  FirebaseOTPService.swift
//  FinTrack
//
//  Bridges the app to Firebase Cloud Functions for OTP delivery/verification.
//  The service exchanges the current Firebase Auth ID token for authorization
//  and expects two HTTPS endpoints (request + verify).
//

import Foundation
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

enum FirebaseOTPError: LocalizedError {
    case backendNotConfigured
    case unauthorized
    case invalidResponse
    case serverError(status: Int, message: String?)
    case decodingError
    case firebaseUnavailable

    var errorDescription: String? {
        switch self {
        case .backendNotConfigured:
            return "Firebase OTP backend is not configured. Update FirebaseBackendConfig."
        case .unauthorized:
            return "Unable to fetch Firebase auth token for OTP request."
        case .invalidResponse:
            return "Received an invalid response from the Firebase OTP backend."
        case .serverError(let status, let message):
            return "Firebase OTP backend error (\(status)): \(message ?? "Unknown error")"
        case .decodingError:
            return "Failed to decode the Firebase OTP backend response."
        case .firebaseUnavailable:
            return "Firebase Auth is not available in this build. Install Firebase packages."
        }
    }
}

final class FirebaseOTPService {
    static let shared = FirebaseOTPService()
    private init() {}

    private struct OTPRequestPayload: Encodable {
        let email: String
    }

    private struct OTPVerifyPayload: Encodable {
        let email: String
        let code: String
    }

    private struct OTPServerResponse: Decodable {
        let success: Bool
        let message: String?
    }

    var isRemoteConfigured: Bool {
        FirebaseBackendConfig.otpRequestURL != nil &&
        FirebaseBackendConfig.otpVerificationURL != nil
    }

    func requestOTP(email: String) async throws {
        guard let url = FirebaseBackendConfig.otpRequestURL else {
            throw FirebaseOTPError.backendNotConfigured
        }
        let payload = OTPRequestPayload(email: email)
        _ = try await performRequest(url: url, payload: payload)
    }

    func verifyOTP(email: String, code: String) async throws -> Bool {
        guard let url = FirebaseBackendConfig.otpVerificationURL else {
            throw FirebaseOTPError.backendNotConfigured
        }
        let payload = OTPVerifyPayload(email: email, code: code)
        let response = try await performRequest(url: url, payload: payload)
        return response.success
    }

    // MARK: - Private helpers

    private func performRequest<T: Encodable>(url: URL, payload: T) async throws -> OTPServerResponse {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let authHeader = try await authHeader() {
            request.setValue(authHeader, forHTTPHeaderField: "Authorization")
        }

        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw FirebaseOTPError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8)
            throw FirebaseOTPError.serverError(status: httpResponse.statusCode, message: message)
        }

        guard !data.isEmpty else {
            return OTPServerResponse(success: true, message: nil)
        }

        do {
            return try JSONDecoder().decode(OTPServerResponse.self, from: data)
        } catch {
            throw FirebaseOTPError.decodingError
        }
    }

    private func authHeader() async throws -> String? {
        #if canImport(FirebaseAuth)
        guard let user = Auth.auth().currentUser else {
            return nil // Allow unauthenticated calls if backend permits it
        }
        let tokenResult: AuthTokenResult = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<AuthTokenResult, Error>) in
            user.getIDTokenResult(forcingRefresh: false) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let result {
                    continuation.resume(returning: result)
                } else {
                    continuation.resume(throwing: FirebaseOTPError.unauthorized)
                }
            }
        }
        return "Bearer \(tokenResult.token)"
        #else
        throw FirebaseOTPError.firebaseUnavailable
        #endif
    }
}

