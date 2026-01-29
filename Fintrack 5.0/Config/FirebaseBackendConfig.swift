//
//  FirebaseBackendConfig.swift
//  FinTrack
//
//  Defines the Cloud Functions endpoints FinTrack calls for OTP delivery
//  Update the projectId/region/function names to match your Firebase backend.
//

import Foundation

enum FirebaseBackendConfig {
    /// Your Firebase project ID (e.g. "fintrack-prod-1234")
    private static let projectId: String = ""

    /// Region where the Cloud Functions are deployed (e.g. "us-central1")
    private static let region: String = "us-central1"

    /// HTTPS function name that generates & emails an OTP.
    private static let requestOtpFunction: String = "requestOtpEmail"

    /// HTTPS function name that verifies a submitted OTP code.
    private static let verifyOtpFunction: String = "verifyOtpCode"

    static var otpRequestURL: URL? {
        guard !projectId.isEmpty else { return nil }
        return URL(string: "https://\(region)-\(projectId).cloudfunctions.net/\(requestOtpFunction)")
    }

    static var otpVerificationURL: URL? {
        guard !projectId.isEmpty else { return nil }
        return URL(string: "https://\(region)-\(projectId).cloudfunctions.net/\(verifyOtpFunction)")
    }
}









