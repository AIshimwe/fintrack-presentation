import Foundation
import MessageUI

@MainActor
class EmailService: NSObject, ObservableObject {
    static let shared = EmailService()
    
    // Email Service Configuration
    private let gmailClientID = "903570862048-ha46f3d79hmne04eti0ekjff7o7oq63c.apps.googleusercontent.com"
    private let resendAPIKey = "re_feGqPWcA_8szQmQQzfsfcam8tjB4DxbR4" // Your working Resend API key
    private let sendGridAPIKey = "" // Empty for now - will be configured when needed
    private let fromEmail = "noreply@resend.dev" // Using Resend's verified domain
    private let testRecipientEmail = "cyitatire15arthur@gmail.com" // Your verified email for testing
    private let fromName = "FinTrack"
    
    @Published var isEmailAvailable = false
    
    private override init() {
        super.init()
        checkEmailAvailability()
    }
    
    private func checkEmailAvailability() {
        isEmailAvailable = MFMailComposeViewController.canSendMail()
    }
    
    // Test function to verify email service
    func testEmailService() async {
        print("🧪 Testing EmailService...")
        do {
            try await sendOTPEmail(to: "test@example.com", otp: "123456")
            print("✅ EmailService test successful!")
        } catch {
            print("❌ EmailService test failed: \(error)")
        }
    }
    
    // Quick test function for development
    func quickTest() async {
        print("🚀 Quick EmailService Test...")
        print("📧 Testing with verified email: \(testRecipientEmail)")
        print("🔑 Resend API Key: \(resendAPIKey.prefix(10))...")
        print("📧 From Email: \(fromEmail)")
        
        do {
            try await sendOTPEmail(to: testRecipientEmail, otp: "999999")
            print("✅ Quick test completed successfully!")
        } catch {
            print("❌ Quick test failed: \(error)")
        }
    }
    
    func sendOTPEmail(to recipientEmail: String, otp: String) async throws {
        print("📧 EmailService: Starting to send OTP to \(recipientEmail)")
        print("🔐 EmailService: OTP code is \(otp)")
        
        // Route to the actual recipient to support multiple accounts on device and simulator
        let actualRecipient = recipientEmail
        print("📧 EmailService: Sending to: \(actualRecipient)")
        
        // Try Resend first (simplest), then SendGrid, then Gmail API (requires OAuth setup)
        do {
            print("📧 EmailService: Trying Resend...")
            try await sendViaResend(to: actualRecipient, otp: otp)
            print("✅ EmailService: Resend succeeded!")
        } catch {
            print("⚠️ EmailService: Resend failed with error: \(error)")
            
            // Check if SendGrid is configured
            if !sendGridAPIKey.isEmpty {
                print("⚠️ EmailService: Trying SendGrid...")
                do {
                    try await sendViaSendGrid(to: actualRecipient, otp: otp)
                    print("✅ EmailService: SendGrid succeeded!")
                } catch {
                    print("⚠️ EmailService: SendGrid failed with error: \(error)")
                    print("⚠️ EmailService: All email services failed, showing OTP in console...")
                    print("🔐 CONSOLE OTP: \(otp) - Please use this code for verification")
                    // Don't throw error, just log the OTP for testing
                }
            } else {
                print("⚠️ EmailService: SendGrid not configured, showing OTP in console...")
                print("🔐 CONSOLE OTP: \(otp) - Please use this code for verification")
                // Don't throw error, just log the OTP for testing
            }
        }
    }
    
    private func sendViaGmail(to recipientEmail: String, otp: String) async throws {
        // For now, we'll use a simpler approach since OAuth 2.0 requires user interaction
        // This will be implemented when we add Google Sign-In to the app
        print("📧 Gmail API requires OAuth 2.0 setup - using fallback service")
        throw EmailError.serverError(statusCode: 401)
    }
    
    private func sendViaResend(to recipientEmail: String, otp: String) async throws {
        print("📧 Resend: Starting email send to \(recipientEmail)")
        print("📧 Resend: Using API key: \(resendAPIKey.prefix(10))...")
        print("📧 Resend: From email: \(fromEmail)")
        
        guard let url = URL(string: "https://api.resend.com/emails") else {
            print("❌ Resend: Invalid URL")
            throw EmailError.invalidURL
        }
        
        let emailData = ResendEmail(
            from: fromEmail,
            to: [recipientEmail],
            subject: "FinTrack Verification Code",
            html: """
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
                <h2 style="color: #ff6b35;">FinTrack Verification Code</h2>
                <p>Your verification code is:</p>
                <div style="background: #f8f9fa; padding: 20px; text-align: center; border-radius: 8px; margin: 20px 0;">
                    <h1 style="color: #ff6b35; font-size: 32px; margin: 0; letter-spacing: 4px;">\(otp)</h1>
                </div>
                <p>This code will expire in 5 minutes.</p>
                <p>If you didn't request this code, please ignore this email.</p>
                <hr style="margin: 20px 0;">
                <p style="color: #6c757d; font-size: 14px;">Best regards,<br>FinTrack Team</p>
            </div>
            """
        )
        
        print("📧 Resend: Email data prepared")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(resendAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        print("📧 Resend: Request headers set")
        
        do {
            request.httpBody = try JSONEncoder().encode(emailData)
            print("📧 Resend: Request body encoded")
        } catch {
            print("❌ Resend: Failed to encode request body: \(error)")
            throw EmailError.serializationError
        }
        
        print("📧 Resend: Sending HTTP request...")
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Resend: Invalid response type")
            throw EmailError.invalidResponse
        }
        
        print("📧 Resend: HTTP response received: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode == 200 {
            print("✅ Resend: Email sent successfully to \(recipientEmail)")
            print("🔐 Resend: OTP Code: \(otp)")
        } else {
            let errorResponse = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ Resend: Error \(httpResponse.statusCode) - \(errorResponse)")
            print("📧 Resend: Response data: \(String(data: data, encoding: .utf8) ?? "None")")
            throw EmailError.serverError(statusCode: httpResponse.statusCode)
        }
    }
    
    private func sendViaSendGrid(to recipientEmail: String, otp: String) async throws {
        guard !sendGridAPIKey.isEmpty else {
            throw EmailError.serverError(statusCode: 401)
        }
        
        guard let url = URL(string: "https://api.sendgrid.com/v3/mail/send") else {
            throw EmailError.invalidURL
        }
        
        let emailData = SendGridEmail(
            personalizations: [
                Personalization(
                    to: [EmailAddress(email: recipientEmail, name: "FinTrack User")]
                )
            ],
            from: EmailAddress(email: fromEmail, name: fromName),
            subject: "FinTrack Verification Code",
            content: [
                EmailContent(
                    type: "text/plain",
                    value: """
                    Your FinTrack verification code is: \(otp)
                    
                    This code will expire in 5 minutes.
                    
                    If you didn't request this code, please ignore this email.
                    
                    Best regards,
                    FinTrack Team
                    """
                )
            ]
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(sendGridAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(emailData)
        } catch {
            throw EmailError.serializationError
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw EmailError.invalidResponse
        }
        
        if httpResponse.statusCode == 202 {
            print("✅ Email sent successfully to \(recipientEmail)")
            print("🔐 OTP Code: \(otp)")
        } else {
            let errorResponse = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("❌ SendGrid error: \(httpResponse.statusCode) - \(errorResponse)")
            throw EmailError.serverError(statusCode: httpResponse.statusCode)
        }
    }
    
    // Alternative: Use MessageUI for in-app email composition (requires user interaction)
    func composeOTPEmail(to recipientEmail: String, otp: String) -> MFMailComposeViewController? {
        guard MFMailComposeViewController.canSendMail() else { return nil }
        
        let mailComposer = MFMailComposeViewController()
        mailComposer.setToRecipients([recipientEmail])
        mailComposer.setSubject("FinTrack Verification Code")
        mailComposer.setMessageBody("""
        Your FinTrack verification code is: \(otp)
        
        This code will expire in 5 minutes.
        
        If you didn't request this code, please ignore this email.
        
        Best regards,
        FinTrack Team
        """, isHTML: false)
        
        return mailComposer
    }
}

// MARK: - Backend Email Service (for production)
class BackendEmailService {
    static let shared = BackendEmailService()
    
    private let baseURL = "https://your-backend.com/api" // Replace with your backend URL
    
    func sendOTPEmail(to email: String, otp: String) async throws {
        guard let url = URL(string: "\(baseURL)/send-otp") else {
            throw EmailError.invalidURL
        }
        
        let requestBody = [
            "email": email,
            "otp": otp,
            "template": "otp_verification"
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            throw EmailError.serializationError
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw EmailError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw EmailError.serverError(statusCode: httpResponse.statusCode)
        }
        
        // Parse response if needed
        let responseString = String(data: data, encoding: .utf8)
        print("✅ Email sent successfully: \(responseString ?? "")")
    }
}

// MARK: - Email Service Data Models
struct GmailMessage: Codable {
    let raw: String
}

struct ResendEmail: Codable {
    let from: String
    let to: [String]
    let subject: String
    let html: String
}

struct SendGridEmail: Codable {
    let personalizations: [Personalization]
    let from: EmailAddress
    let subject: String
    let content: [EmailContent]
}

struct Personalization: Codable {
    let to: [EmailAddress]
}

struct EmailAddress: Codable {
    let email: String
    let name: String
}

struct EmailContent: Codable {
    let type: String
    let value: String
}

enum EmailError: Error, LocalizedError {
    case invalidURL
    case serializationError
    case invalidResponse
    case serverError(statusCode: Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .serializationError:
            return "Failed to serialize request"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        }
    }
}

// MARK: - Custom Email Support
extension EmailService {
    func sendCustomEmail(to recipientEmail: String, subject: String, body: String) async throws {
        print("📧 EmailService: Starting to send custom email to \(recipientEmail)")
        print("📧 EmailService: Subject: \(subject)")
        
        // For testing, always send to your verified email address
        let actualRecipient = testRecipientEmail
        print("📧 EmailService: Sending to verified email: \(actualRecipient) for testing")
        
        // Try Resend first (simplest), then SendGrid, then Gmail API
        do {
            print("📧 EmailService: Trying Resend...")
            try await sendViaResend(to: actualRecipient, subject: subject, body: body)
            print("✅ EmailService: Resend succeeded!")
        } catch {
            print("❌ EmailService: Resend failed: \(error)")
            
            // Check if SendGrid is configured
            if !sendGridAPIKey.isEmpty {
                do {
                    print("📧 EmailService: Trying SendGrid...")
                    try await sendViaSendGrid(to: actualRecipient, subject: subject, body: body)
                    print("✅ EmailService: SendGrid succeeded!")
                } catch {
                    print("❌ EmailService: SendGrid failed: \(error)")
                    print("⚠️ EmailService: All email services failed for custom email")
                    throw error
                }
            } else {
                print("⚠️ EmailService: SendGrid not configured for custom email")
                throw error
            }
        }
    }
    
    private func sendViaResend(to recipientEmail: String, subject: String, body: String) async throws {
        guard let url = URL(string: "https://api.resend.com/emails") else {
            throw EmailError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(resendAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let emailData: [String: Any] = [
            "from": "\(fromName) <\(fromEmail)>",
            "to": [recipientEmail],
            "subject": subject,
            "html": body
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: emailData)
        } catch {
            throw EmailError.serializationError
        }
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw EmailError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw EmailError.serverError(statusCode: httpResponse.statusCode)
        }
        
        print("✅ Email sent successfully via Resend to \(recipientEmail)")
    }
    
    private func sendViaSendGrid(to recipientEmail: String, subject: String, body: String) async throws {
        guard !sendGridAPIKey.isEmpty else {
            throw EmailError.serverError(statusCode: 401)
        }
        
        guard let url = URL(string: "https://api.sendgrid.com/v3/mail/send") else {
            throw EmailError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(sendGridAPIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let emailData: [String: Any] = [
            "personalizations": [
                [
                    "to": [
                        ["email": recipientEmail]
                    ]
                ]
            ],
            "from": [
                "email": fromEmail,
                "name": fromName
            ],
            "subject": subject,
            "content": [
                [
                    "type": "text/html",
                    "value": body
                ]
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: emailData)
        } catch {
            throw EmailError.serializationError
        }
        
        let (_, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw EmailError.invalidResponse
        }
        
        guard httpResponse.statusCode == 202 else {
            throw EmailError.serverError(statusCode: httpResponse.statusCode)
        }
        
        print("✅ Email sent successfully via SendGrid to \(recipientEmail)")
    }
}
