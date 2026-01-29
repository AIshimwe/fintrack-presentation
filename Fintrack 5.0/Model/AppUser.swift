//
//  AppUser.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import Foundation

enum UserRole: String, Codable, CaseIterable, Identifiable {
    case admin
    case user
    var id: String { rawValue }
}

struct AppUser: Identifiable, Codable {
    let id: UUID
    var fullName: String
    var email: String
    var password: String
    var phoneNumber: String?
    var hasTOTP: Bool
    // Profile fields
    var role: UserRole
    var preferredCurrencyCode: String // e.g. "USD"
    var profileImageFilename: String? // stored in Documents
    var notificationsEnabled: Bool

    init(id: UUID,
         fullName: String,
         email: String,
         password: String,
         phoneNumber: String? = nil,
         hasTOTP: Bool = false,
         role: UserRole = .user,
         preferredCurrencyCode: String = Locale.current.currency?.identifier ?? "USD",
         profileImageFilename: String? = nil,
         notificationsEnabled: Bool = true) {
        self.id = id
        self.fullName = fullName
        self.email = email
        self.password = password
        self.phoneNumber = phoneNumber
        self.hasTOTP = hasTOTP
        self.role = role
        self.preferredCurrencyCode = preferredCurrencyCode
        self.profileImageFilename = profileImageFilename
        self.notificationsEnabled = notificationsEnabled
    }

    // Backward-compatible decoding for existing data without hasTOTP
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        fullName = try container.decode(String.self, forKey: .fullName)
        email = try container.decode(String.self, forKey: .email)
        password = try container.decode(String.self, forKey: .password)
        phoneNumber = try? container.decode(String?.self, forKey: .phoneNumber)
        hasTOTP = (try? container.decode(Bool.self, forKey: .hasTOTP)) ?? false
        role = (try? container.decode(UserRole.self, forKey: .role)) ?? .user
        preferredCurrencyCode = (try? container.decode(String.self, forKey: .preferredCurrencyCode)) ?? (Locale.current.currency?.identifier ?? "USD")
        profileImageFilename = try? container.decode(String?.self, forKey: .profileImageFilename)
        notificationsEnabled = (try? container.decode(Bool.self, forKey: .notificationsEnabled)) ?? true
    }
}
