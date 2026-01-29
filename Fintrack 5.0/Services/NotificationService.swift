//
//  NotificationService.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import Foundation
import SwiftUI
#if canImport(FirebaseAuth)
import FirebaseAuth
#endif

@MainActor
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var settings: NotificationSettings = NotificationSettings()
    
    private let emailService = EmailService.shared
    private let settingsKey = "notificationSettings"
    private let firestoreService = FirestoreService.shared
    
    private init() {
        loadSettings()
    }
    
    // MARK: - Settings Management
    func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(NotificationSettings.self, from: data) {
            settings = decoded
        }
    }
    
    func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
    }
    
    // MARK: - Notification Triggers
    
    func checkLargeTransaction(_ transaction: Transaction) {
        guard settings.largeTransactionEnabled,
              settings.emailNotificationsEnabled,
              !settings.emailAddress.isEmpty,
              transaction.amount >= settings.largeTransactionThreshold else {
            return
        }
        
        recordNotification(
            title: "Large Transaction",
            body: "A \(transaction.type.rawValue) of \(String(format: "%.2f", transaction.amount)) was recorded in \(transaction.category).",
            type: .largeTransaction,
            severity: .warning,
            metadata: [
                "category": transaction.category,
                "amount": String(transaction.amount),
                "type": transaction.type.rawValue
            ]
        )
        
        Task {
            await sendLargeTransactionAlert(transaction)
        }
    }
    
    func checkLowBalance(_ balance: Double) {
        guard settings.lowBalanceEnabled,
              settings.emailNotificationsEnabled,
              !settings.emailAddress.isEmpty,
              balance <= settings.lowBalanceThreshold else {
            return
        }
        
        // Avoid spam - only send once per day
        if let lastSent = settings.lastLowBalanceAlertSent,
           Calendar.current.isDate(lastSent, inSameDayAs: Date()) {
            return
        }
        
        Task {
            await sendLowBalanceAlert(balance)
            settings.lastLowBalanceAlertSent = Date()
            saveSettings()
        }
        
        recordNotification(
            title: "Low Balance",
            body: "Your balance is \(String(format: "%.2f", balance)), below your threshold.",
            type: .lowBalance,
            severity: .critical,
            metadata: [
                "balance": String(balance),
                "threshold": String(settings.lowBalanceThreshold)
            ]
        )
    }
    
    func checkBudgetAlerts(for category: String, spent: Double, budget: Double) {
        guard settings.budgetAlertEnabled,
              settings.emailNotificationsEnabled,
              !settings.emailAddress.isEmpty,
              budget > 0 else {
            return
        }
        
        let spentPercentage = spent / budget
        
        // Check if budget is exceeded
        if spentPercentage >= 1.0 {
            // Avoid spam - only send once per day per category
            if let lastSent = settings.lastBudgetAlertSent[category],
               Calendar.current.isDate(lastSent, inSameDayAs: Date()) {
                return
            }
            
            Task {
                await sendBudgetExceededAlert(category: category, spent: spent, budget: budget)
                settings.lastBudgetAlertSent[category] = Date()
                saveSettings()
            }
            
            recordNotification(
                title: "Budget Exceeded",
                body: "You exceeded your \(category) budget by \(String(format: "%.2f", spent - budget)).",
                type: .budgetExceeded,
                severity: .critical,
                metadata: [
                    "category": category,
                    "spent": String(spent),
                    "budget": String(budget)
                ]
            )
        }
        // Check if approaching budget limit
        else if spentPercentage >= settings.budgetWarningPercentage {
            // Avoid spam - only send once per day per category
            if let lastSent = settings.lastBudgetAlertSent[category],
               Calendar.current.isDate(lastSent, inSameDayAs: Date()) {
                return
            }
            
            Task {
                await sendBudgetWarningAlert(category: category, spent: spent, budget: budget)
                settings.lastBudgetAlertSent[category] = Date()
                saveSettings()
            }
            
            recordNotification(
                title: "Budget Warning",
                body: "You have used \(String(format: "%.0f", spentPercentage * 100))% of your \(category) budget.",
                type: .budgetWarning,
                severity: .warning,
                metadata: [
                    "category": category,
                    "spent": String(spent),
                    "budget": String(budget)
                ]
            )
        }
    }
    
    func checkWeeklySummary(transactions: [Transaction] = []) {
        guard settings.weeklySummaryEnabled,
              settings.emailNotificationsEnabled,
              !settings.emailAddress.isEmpty else {
            return
        }
        
        // Check if it's the right day of the week
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        
        // Convert to Monday = 1 format
        let mondayBasedWeekday = weekday == 1 ? 7 : weekday - 1
        
        guard mondayBasedWeekday == settings.weeklySummaryDay else {
            return
        }
        
        // Avoid spam - only send once per week
        if let lastSent = settings.lastWeeklySummarySent,
           calendar.isDate(lastSent, equalTo: today, toGranularity: .weekOfYear) {
            return
        }
        
        Task {
            await sendWeeklySummary(transactions: transactions)
            settings.lastWeeklySummarySent = Date()
            saveSettings()
        }
        
        recordNotification(
            title: "Weekly Summary",
            body: "Your weekly summary is ready.",
            type: .weeklySummary,
            severity: .info,
            metadata: [:]
        )
    }

    private func recordNotification(
        title: String,
        body: String,
        type: AppNotificationType,
        severity: AppNotificationSeverity,
        metadata: [String: String]
    ) {
        guard let householdId = UserDefaults.standard.string(forKey: "currentHouseholdId"),
              !householdId.isEmpty else { return }
        let notification = AppNotification(
            id: UUID().uuidString,
            title: title,
            body: body,
            type: type,
            severity: severity,
            createdAt: Date(),
            readAt: nil,
            metadata: metadata
        )
        Task {
            try? await firestoreService.addNotification(householdId: householdId, notification: notification)
        }
    }
    
    // MARK: - Email Sending Methods
    
    private func sendLargeTransactionAlert(_ transaction: Transaction) async {
        let subject = "🚨 Large Transaction Alert - FinTrack"
        let body = """
        <html>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
            <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #19376D;">Large Transaction Alert</h2>
                <p>We've detected a large transaction in your FinTrack account:</p>
                
                <div style="background-color: #f5f5f5; padding: 15px; border-radius: 8px; margin: 20px 0;">
                    <p><strong>Amount:</strong> $\(String(format: "%.2f", transaction.amount))</p>
                    <p><strong>Type:</strong> \(transaction.type.rawValue.capitalized)</p>
                    <p><strong>Category:</strong> \(transaction.category)</p>
                    <p><strong>Date:</strong> \(DateFormatter.localizedString(from: transaction.date, dateStyle: .medium, timeStyle: .short))</p>
                    \(transaction.notes.isEmpty ? "" : "<p><strong>Notes:</strong> \(transaction.notes)</p>")
                </div>
                
                <p>If this transaction looks suspicious or incorrect, please review your account immediately.</p>
                
                <p style="color: #666; font-size: 12px; margin-top: 30px;">
                    This alert was triggered because the transaction amount exceeded your threshold of $\(String(format: "%.2f", settings.largeTransactionThreshold)).
                </p>
            </div>
        </body>
        </html>
        """
        
        do {
            try await emailService.sendCustomEmail(to: settings.emailAddress, subject: subject, body: body)
            print("✅ Large transaction alert sent successfully")
        } catch {
            print("❌ Failed to send large transaction alert: \(error)")
        }
    }
    
    private func sendLowBalanceAlert(_ balance: Double) async {
        let subject = "⚠️ Low Balance Alert - FinTrack"
        let body = """
        <html>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
            <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #F44336;">Low Balance Alert</h2>
                <p>Your account balance has dropped below your set threshold:</p>
                
                <div style="background-color: #ffebee; padding: 15px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #F44336;">
                    <p><strong>Current Balance:</strong> $\(String(format: "%.2f", balance))</p>
                    <p><strong>Threshold:</strong> $\(String(format: "%.2f", settings.lowBalanceThreshold))</p>
                </div>
                
                <p>Consider reviewing your recent expenses and adjusting your budget if necessary.</p>
                
                <p style="color: #666; font-size: 12px; margin-top: 30px;">
                    This alert was triggered because your balance dropped below $\(String(format: "%.2f", settings.lowBalanceThreshold)).
                </p>
            </div>
        </body>
        </html>
        """
        
        do {
            try await emailService.sendCustomEmail(to: settings.emailAddress, subject: subject, body: body)
            print("✅ Low balance alert sent successfully")
        } catch {
            print("❌ Failed to send low balance alert: \(error)")
        }
    }
    
    private func sendBudgetWarningAlert(category: String, spent: Double, budget: Double) async {
        let percentage = (spent / budget) * 100
        let subject = "⚠️ Budget Warning - \(category) - FinTrack"
        let body = """
        <html>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
            <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #FF9800;">Budget Warning</h2>
                <p>You're approaching your budget limit for <strong>\(category)</strong>:</p>
                
                <div style="background-color: #fff3e0; padding: 15px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #FF9800;">
                    <p><strong>Category:</strong> \(category)</p>
                    <p><strong>Spent:</strong> $\(String(format: "%.2f", spent))</p>
                    <p><strong>Budget:</strong> $\(String(format: "%.2f", budget))</p>
                    <p><strong>Percentage Used:</strong> \(String(format: "%.1f", percentage))%</p>
                </div>
                
                <p>You have $\(String(format: "%.2f", budget - spent)) remaining in your \(category) budget.</p>
                
                <p style="color: #666; font-size: 12px; margin-top: 30px;">
                    This warning was triggered when you reached \(String(format: "%.0f", settings.budgetWarningPercentage * 100))% of your budget.
                </p>
            </div>
        </body>
        </html>
        """
        
        do {
            try await emailService.sendCustomEmail(to: settings.emailAddress, subject: subject, body: body)
            print("✅ Budget warning alert sent successfully")
        } catch {
            print("❌ Failed to send budget warning alert: \(error)")
        }
    }
    
    private func sendBudgetExceededAlert(category: String, spent: Double, budget: Double) async {
        let overage = spent - budget
        let subject = "🚨 Budget Exceeded - \(category) - FinTrack"
        let body = """
        <html>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
            <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #F44336;">Budget Exceeded</h2>
                <p>You have exceeded your budget for <strong>\(category)</strong>:</p>
                
                <div style="background-color: #ffebee; padding: 15px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #F44336;">
                    <p><strong>Category:</strong> \(category)</p>
                    <p><strong>Spent:</strong> $\(String(format: "%.2f", spent))</p>
                    <p><strong>Budget:</strong> $\(String(format: "%.2f", budget))</p>
                    <p><strong>Overage:</strong> $\(String(format: "%.2f", overage))</p>
                </div>
                
                <p>Consider reviewing your spending in this category and adjusting your budget if necessary.</p>
                
                <p style="color: #666; font-size: 12px; margin-top: 30px;">
                    This alert was triggered when you exceeded your budget limit.
                </p>
            </div>
        </body>
        </html>
        """
        
        do {
            try await emailService.sendCustomEmail(to: settings.emailAddress, subject: subject, body: body)
            print("✅ Budget exceeded alert sent successfully")
        } catch {
            print("❌ Failed to send budget exceeded alert: \(error)")
        }
    }
    
    private func sendWeeklySummary(transactions: [Transaction]) async {
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        
        // Filter transactions from the past week
        let weeklyTransactions = transactions.filter { transaction in
            transaction.date >= weekAgo && transaction.date <= today
        }
        
        let totalIncome = weeklyTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
        
        let totalExpenses = weeklyTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
        
        let netBalance = totalIncome - totalExpenses
        
        let subject = "📊 Weekly Spending Summary - FinTrack"
        let body = """
        <html>
        <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
            <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                <h2 style="color: #19376D;">Weekly Spending Summary</h2>
                <p>Here's your financial summary for this week:</p>
                
                <div style="background-color: #f5f5f5; padding: 15px; border-radius: 8px; margin: 20px 0;">
                    <p><strong>Total Income:</strong> $\(String(format: "%.2f", totalIncome))</p>
                    <p><strong>Total Expenses:</strong> $\(String(format: "%.2f", totalExpenses))</p>
                    <p><strong>Net Balance:</strong> $\(String(format: "%.2f", netBalance))</p>
                    <p><strong>Transactions:</strong> \(weeklyTransactions.count)</p>
                </div>
                
                <p>Keep up the great work managing your finances!</p>
                
                <p style="color: #666; font-size: 12px; margin-top: 30px;">
                    This summary is sent every week on your selected day.
                </p>
            </div>
        </body>
        </html>
        """
        
        do {
            try await emailService.sendCustomEmail(to: settings.emailAddress, subject: subject, body: body)
            print("✅ Weekly summary sent successfully")
        } catch {
            print("❌ Failed to send weekly summary: \(error)")
        }
    }
}
