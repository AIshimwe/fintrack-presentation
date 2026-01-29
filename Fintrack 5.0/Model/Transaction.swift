//
//  Transaction.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//
//
//  Transaction.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import Foundation

enum TransactionType: String, Codable, CaseIterable {
    case income
    case expense
}

struct Transaction: Identifiable, Codable {
    let id: UUID
    let type: TransactionType
    let amount: Double
    let category: String
    let date: Date
    let notes: String
    var ownerEmail: String? = nil
    
    // Localized category name
    @MainActor
    var localizedCategory: String {
        switch category {
        case "Food & Dining": return TranslationKeys.Categories.food.localized
        case "Transportation": return TranslationKeys.Categories.transportation.localized
        case "Entertainment": return TranslationKeys.Categories.entertainment.localized
        case "Shopping": return TranslationKeys.Categories.shopping.localized
        case "Healthcare": return TranslationKeys.Categories.healthcare.localized
        case "Education": return TranslationKeys.Categories.education.localized
        case "Utilities": return TranslationKeys.Categories.utilities.localized
        case "Housing": return TranslationKeys.Categories.rent.localized
        case "Salary": return TranslationKeys.Categories.salary.localized
        case "Freelance": return TranslationKeys.Categories.freelance.localized
        case "Investment": return TranslationKeys.Categories.investment.localized
        default: return category
        }
    }
}

// MARK: - Category Management
extension TransactionType {
    var categories: [String] {
        switch self {
        case .income:
            return [
                "Salary",
                "Freelance",
                "Investment",
                "Business",
                "Gift",
                "Refund",
                "Bonus",
                "Commission",
                "Rental Income",
                "Other Income"
            ]
        case .expense:
            return [
                "Food & Dining",
                "Transportation",
                "Housing",
                "Utilities",
                "Entertainment",
                "Shopping",
                "Healthcare",
                "Education",
                "Insurance",
                "Subscriptions",
                "Travel",
                "Other Expenses"
            ]
        }
    }
}
