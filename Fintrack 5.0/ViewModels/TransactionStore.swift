//
//  TransactionStore.swift
//  FinTrack
//
//  Created by Agasaro Auca on 20/08/2025.
//

import Foundation

final class TransactionStore {
    static let shared = TransactionStore()
    
    private init() {
        ensureSeedFileIfNeeded()
    }

    private let transactionsFileName = "transactions.json"
    private let budgetsFileName = "budgets.json"
    private let monthlyBudgetFileName = "monthly_budget.json"

    private var documentsURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    private var transactionsURL: URL {
        documentsURL.appendingPathComponent(transactionsFileName)
    }
    private var budgetsURL: URL {
        documentsURL.appendingPathComponent(budgetsFileName)
    }
    private var monthlyBudgetURL: URL {
        documentsURL.appendingPathComponent(monthlyBudgetFileName)
    }

    private lazy var decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private lazy var encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes, .sortedKeys]
        return e
    }()

    private func ensureSeedFileIfNeeded() {
        if !FileManager.default.fileExists(atPath: transactionsURL.path) {
            try? saveTransactionsInternal([])
        }
        if !FileManager.default.fileExists(atPath: budgetsURL.path) {
            try? saveBudgetsDictionary([:])
        }
        if !FileManager.default.fileExists(atPath: monthlyBudgetURL.path) {
            try? saveMonthlyBudgetDictionary([:])
        }
    }

    // MARK: - Transactions
    func loadTransactions(for email: String?) -> [Transaction] {
        guard let email = sanitizeEmail(email) else { return [] }
        ensureSeedFileIfNeeded()
        
        do {
            let allTransactions = try loadAllTransactions()
            return allTransactions.filter { $0.ownerEmail?.lowercased() == email }
        } catch {
            return []
        }
    }

    func saveTransactions(_ txs: [Transaction], for email: String?) throws {
        guard let currentEmail = sanitizeEmail(email) else { return }
        ensureSeedFileIfNeeded()
        
        let existingData = (try? Data(contentsOf: transactionsURL)) ?? Data()
        let existingTransactions = (try? decoder.decode([Transaction].self, from: existingData)) ?? []
        
        let remainingTransactions = existingTransactions.filter { transaction in
            guard let owner = transaction.ownerEmail?.lowercased() else { return false }
            return owner != currentEmail
        }
        
        let normalizedTransactions = txs.map { transaction -> Transaction in
            var mutableTransaction = transaction
            if mutableTransaction.ownerEmail == nil {
                mutableTransaction.ownerEmail = currentEmail
            }
            return mutableTransaction
        }
        
        try saveTransactionsInternal(remainingTransactions + normalizedTransactions)
    }
    
    private func saveTransactionsInternal(_ txs: [Transaction]) throws {
        let data = try encoder.encode(txs)
        try data.write(to: transactionsURL, options: .atomic)
    }
    
    private func loadAllTransactions() throws -> [Transaction] {
        let data = try Data(contentsOf: transactionsURL)
        return try decoder.decode([Transaction].self, from: data)
    }

    // MARK: - Category Budgets
    func loadBudgets(for email: String?) -> [String: Double] {
        guard let email = sanitizeEmail(email) else { return [:] }
        ensureSeedFileIfNeeded()
        
        do {
            let data = try Data(contentsOf: budgetsURL)
            if let nested = try? decoder.decode([String: [String: Double]].self, from: data) {
                return nested[email] ?? [:]
            }
            if let legacy = try? decoder.decode([String: Double].self, from: data) {
                var migrated: [String: [String: Double]] = [:]
                migrated[email] = legacy
                try saveBudgetsDictionary(migrated)
                return legacy
            }
        } catch {
            return [:]
        }
        
        return [:]
    }
    
    func saveBudgets(_ budgets: [String: Double], for email: String?) throws {
        guard let email = sanitizeEmail(email) else { return }
        ensureSeedFileIfNeeded()
        
        let existingData = (try? Data(contentsOf: budgetsURL)) ?? Data()
        var budgetsByUser = (try? decoder.decode([String: [String: Double]].self, from: existingData)) ?? [:]
        budgetsByUser[email] = budgets
        try saveBudgetsDictionary(budgetsByUser)
    }

    // MARK: - Monthly Budget Persistence
    func loadMonthlyBudget(for email: String?) -> Double {
        guard let email = sanitizeEmail(email) else { return 0.0 }
        ensureSeedFileIfNeeded()
        
        do {
            let data = try Data(contentsOf: monthlyBudgetURL)
            if let nested = try? decoder.decode([String: Double].self, from: data) {
                return nested[email] ?? 0.0
            }
            if let legacy = try? decoder.decode(Double.self, from: data) {
                let migrated = [email: legacy]
                try saveMonthlyBudgetDictionary(migrated)
                return legacy
            }
        } catch {
            return 0.0
        }
        
        return 0.0
    }
    
    func saveMonthlyBudget(_ amount: Double, for email: String?) {
        guard let email = sanitizeEmail(email) else { return }
        ensureSeedFileIfNeeded()
        
        let existingData = (try? Data(contentsOf: monthlyBudgetURL)) ?? Data()
        var monthlyBudgets = (try? decoder.decode([String: Double].self, from: existingData)) ?? [:]
        monthlyBudgets[email] = amount
        
        do {
            try saveMonthlyBudgetDictionary(monthlyBudgets)
        } catch {
            print("Failed to save monthly budget: \(error)")
        }
    }

    // MARK: - Resets
    func resetTransactionsAndBudgets(for email: String?) {
        guard let email = sanitizeEmail(email) else { return }
        
        do {
            let remainingTransactions = (try? loadAllTransactions())?.filter { $0.ownerEmail?.lowercased() != email } ?? []
            try saveTransactionsInternal(remainingTransactions)
        } catch {
            // Ignore failures; data will be re-created on demand
        }
        
        do {
            let existingData = (try? Data(contentsOf: budgetsURL)) ?? Data()
            var budgetsByUser = (try? decoder.decode([String: [String: Double]].self, from: existingData)) ?? [:]
            budgetsByUser.removeValue(forKey: email)
            try saveBudgetsDictionary(budgetsByUser)
        } catch {
            // Ignore failures; data will be re-created on demand
        }
        
        do {
            let existingData = (try? Data(contentsOf: monthlyBudgetURL)) ?? Data()
            var monthlyBudgets = (try? decoder.decode([String: Double].self, from: existingData)) ?? [:]
            monthlyBudgets.removeValue(forKey: email)
            try saveMonthlyBudgetDictionary(monthlyBudgets)
        } catch {
            // Ignore failures; data will be re-created on demand
        }
    }
    
    // MARK: - Helpers
    private func sanitizeEmail(_ email: String?) -> String? {
        guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              !email.isEmpty else { return nil }
        return email
    }
    
    private func saveBudgetsDictionary(_ dictionary: [String: [String: Double]]) throws {
        let data = try encoder.encode(dictionary)
        try data.write(to: budgetsURL, options: .atomic)
    }
    
    private func saveMonthlyBudgetDictionary(_ dictionary: [String: Double]) throws {
        let data = try encoder.encode(dictionary)
        try data.write(to: monthlyBudgetURL, options: .atomic)
    }
}
