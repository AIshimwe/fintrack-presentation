import Foundation

/// Represents the type of multi-factor verification being performed.
enum MFAMode {
    case email(email: String)
    case totp(email: String)
}


