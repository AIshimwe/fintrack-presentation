//
//  AppNotification.swift
//  FinTrack
//
//  In-app notifications for user-specific alerts.
//

import Foundation

enum AppNotificationType: String, Codable, CaseIterable {
    case largeTransaction
    case lowBalance
    case budgetWarning
    case budgetExceeded
    case weeklySummary
    case system
}

enum AppNotificationSeverity: String, Codable, CaseIterable {
    case info
    case warning
    case critical
}

struct AppNotification: Identifiable, Codable {
    let id: String
    let title: String
    let body: String
    let type: AppNotificationType
    let severity: AppNotificationSeverity
    let createdAt: Date
    var readAt: Date?
    var metadata: [String: String]?
}

