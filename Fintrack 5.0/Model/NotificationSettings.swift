//
//  NotificationSettings.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import Foundation

struct NotificationSettings: Codable {
    // Large Transaction Alert
    var largeTransactionEnabled: Bool = true
    var largeTransactionThreshold: Double = 1000.0
    
    // Low Balance Alert
    var lowBalanceEnabled: Bool = true
    var lowBalanceThreshold: Double = 100.0
    
    // Budget Alert
    var budgetAlertEnabled: Bool = true
    var budgetWarningPercentage: Double = 0.8 // 80% of budget
    
    // Weekly Summary
    var weeklySummaryEnabled: Bool = true
    var weeklySummaryDay: Int = 1 // Monday (1 = Monday, 7 = Sunday)
    
    // Email Settings
    var emailNotificationsEnabled: Bool = true
    var emailAddress: String = ""
    
    // Last sent timestamps to avoid spam
    var lastWeeklySummarySent: Date?
    var lastBudgetAlertSent: [String: Date] = [:] // category -> date
    var lastLowBalanceAlertSent: Date?
}

// MARK: - Notification Types
enum NotificationType {
    case largeTransaction(amount: Double)
    case lowBalance(balance: Double)
    case budgetWarning(category: String, spent: Double, budget: Double)
    case budgetExceeded(category: String, spent: Double, budget: Double)
    case weeklySummary(income: Double, expenses: Double, balance: Double)
}

// MARK: - Notification Data
struct NotificationData {
    let type: NotificationType
    let timestamp: Date
    let userEmail: String
}


