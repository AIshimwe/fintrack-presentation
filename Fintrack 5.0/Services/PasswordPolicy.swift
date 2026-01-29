//
//  PasswordPolicy.swift
//  FinTrack 5.0
//
//  Strong password validation helpers used during sign-up and sensitive changes.
//

import Foundation

struct PasswordPolicy {
    static func evaluate(password: String, email: String) -> PasswordValidationResult {
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        var requirements: [PasswordRequirement] = []
        
        requirements.append(
            PasswordRequirement(
                title: "At least 12 characters",
                isSatisfied: password.count >= 12
            )
        )
        requirements.append(
            PasswordRequirement(
                title: "Contains uppercase letter",
                isSatisfied: password.rangeOfCharacter(from: .uppercaseLetters) != nil
            )
        )
        requirements.append(
            PasswordRequirement(
                title: "Contains lowercase letter",
                isSatisfied: password.rangeOfCharacter(from: .lowercaseLetters) != nil
            )
        )
        requirements.append(
            PasswordRequirement(
                title: "Contains a number",
                isSatisfied: password.rangeOfCharacter(from: .decimalDigits) != nil
            )
        )
        let specialCharacters = CharacterSet(charactersIn: "!@#$%^&*()_+-={}[]|:\";'<>?,./`~")
        requirements.append(
            PasswordRequirement(
                title: "Contains a special character",
                isSatisfied: password.rangeOfCharacter(from: specialCharacters) != nil
            )
        )
        
        requirements.append(
            PasswordRequirement(
                title: "Does not include email username",
                isSatisfied: {
                    let username = email.split(separator: "@").first.map(String.init) ?? ""
                    guard !username.isEmpty else { return true }
                    return !password.lowercased().contains(username.lowercased())
                }()
            )
        )
        
        requirements.append(
            PasswordRequirement(
                title: "No repeating sequences (e.g. aaa, 111)",
                isSatisfied: !hasTripleRepeat(password)
            )
        )
        
        let satisfiedCount = requirements.filter { $0.isSatisfied }.count
        let score = Double(satisfiedCount) / Double(requirements.count)
        
        if trimmedPassword.isEmpty {
            let emptyRequirements = requirements.map {
                PasswordRequirement(title: $0.title, isSatisfied: false)
            }
            return PasswordValidationResult(isValid: false, score: 0, requirements: emptyRequirements)
        }

        return PasswordValidationResult(
            isValid: score == 1.0,
            score: score,
            requirements: requirements
        )
    }
    
    private static func hasTripleRepeat(_ password: String) -> Bool {
        guard password.count >= 3 else { return false }
        let chars = Array(password)
        for idx in 2..<chars.count {
            if chars[idx] == chars[idx - 1], chars[idx - 1] == chars[idx - 2] {
                return true
            }
        }
        return false
    }
}

struct PasswordRequirement: Identifiable {
    let id = UUID()
    let title: String
    let isSatisfied: Bool
}

struct PasswordValidationResult {
    let isValid: Bool
    let score: Double
    let requirements: [PasswordRequirement]
    
    static let empty = PasswordValidationResult(isValid: false, score: 0, requirements: [])
}













