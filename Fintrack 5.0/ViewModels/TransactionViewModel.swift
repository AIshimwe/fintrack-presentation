//
//  TransactionViewModel.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import Foundation
#if canImport(FirebaseFirestore)
import FirebaseFirestore
#endif

struct MonthlyData: Identifiable {
    let id = UUID()
    let month: Date
    let income: Double
    let expense: Double
}

struct DailyData: Identifiable {
    let id = UUID()
    let date: Date
    let balance: Double
}

@MainActor
class TransactionViewModel: ObservableObject {
    @Published private(set) var transactions: [Transaction] = []
    @Published var budgets: [String: Double] = [:]
    @Published var monthlyBudget: Double = 0.0
    @Published var selectedMonth: Date = Date()
    @Published var budgetNotice: String? = nil
    @Published var transactionNotice: String? = nil
    
    private let firestoreService = FirestoreService.shared
    private var currentHouseholdId: String? {
        didSet {
            guard oldValue != currentHouseholdId else { return }
            reloadDataForCurrentUser()
        }
    }
    private var transactionsListener: ListenerRegistration?
    private var authUserObserver: NSObjectProtocol?
    
    init() {
        // Initialize selectedMonth to current month
        let calendar = Calendar.current
        let now = Date()
        if let currentMonth = calendar.dateInterval(of: .month, for: now)?.start {
            selectedMonth = currentMonth
        }
        
        authUserObserver = NotificationCenter.default.addObserver(
            forName: .authUserDidChange,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self else { return }
        let householdId = notification.userInfo?["householdId"] as? String
            Task { @MainActor in
            self.currentHouseholdId = householdId?.isEmpty == false ? householdId : nil
            }
        }
        
        // Clean up any duplicate transactions on init
        removeDuplicateTransactions()
    }
    
    deinit {
        if let observer = authUserObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        Task { @MainActor in
            #if canImport(FirebaseFirestore)
            firestoreService.removeListener(transactionsListener)
            #endif
        }
    }
    
    func updateHouseholdContext(householdId: String?) {
        currentHouseholdId = householdId?.isEmpty == false ? householdId : nil
    }
    
    // MARK: - Deduplication
    
    /// Remove duplicate transactions based on ID
    private func removeDuplicateTransactions() {
        let uniqueTransactions = Array(Dictionary(grouping: transactions, by: \.id).values.compactMap { $0.first })
        let duplicateCount = transactions.count - uniqueTransactions.count
        
        if duplicateCount > 0 {
            print("⚠️ Found and removed \(duplicateCount) duplicate transaction(s)")
            transactions = uniqueTransactions.sorted { $0.date > $1.date }
        }
    }
    
    private func reloadDataForCurrentUser() {
        #if canImport(FirebaseFirestore)
        firestoreService.removeListener(transactionsListener)
        transactionsListener = nil
        #endif
        guard let householdId = currentHouseholdId else {
            transactions = []
            budgets = [:]
            monthlyBudget = 0.0
            return
        }
        
        #if canImport(FirebaseFirestore)
        transactionsListener = firestoreService.listenToTransactions(householdId: householdId) { [weak self] transactions in
            guard let self else { return }
            self.transactions = transactions
            self.removeDuplicateTransactions()
            self.checkBalanceAlerts()
            self.checkBudgetAlerts()
        }
        #else
        // Firestore not available; keep empty data
        transactions = []
        #endif
        
        Task {
            await loadBudgets()
            await loadMonthlyBudget()
        }
    }

    // MARK: - Computed Properties
    
    /// Transactions filtered to the selected month
    /// Note: Uses local timezone for month boundaries to match user expectations.
    /// Transactions are stored with Date objects which contain timezone info.
    /// Month comparison uses Calendar.current which respects device timezone.
    var filteredTransactions: [Transaction] {
        let calendar = Calendar.current
        
        // Get the start and end of the selected month in local timezone
        guard let monthStart = calendar.dateInterval(of: .month, for: selectedMonth)?.start,
              let monthEnd = calendar.dateInterval(of: .month, for: selectedMonth)?.end else {
            return []
        }
        
        // Filter transactions within the month boundaries
        return transactions.filter { tx in
            tx.date >= monthStart && tx.date < monthEnd
        }
        .sorted { $0.date > $1.date } // Most recent first
    }
    
    // Load from JSON file
    func loadTransactions() {
        // Firestore listener keeps transactions in sync.
    }
    
    func loadBudgets() async {
        guard let householdId = currentHouseholdId else { return }
        do {
            let remoteBudgets = try await firestoreService.getBudgets(householdId: householdId)
            budgets = remoteBudgets
        } catch {
            print("Failed to load budgets: \(error)")
        }
    }

    // Add a new transaction with deduplication
    func addTransaction(_ transaction: Transaction) {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        if role == "member" && transaction.type == .income {
            transactionNotice = "Members can only record expenses."
            return
        }
        // Check for duplicates by ID
        guard !transactions.contains(where: { $0.id == transaction.id }) else {
            print("⚠️ Transaction with ID \(transaction.id) already exists, skipping...")
            return
        }

        transactions.append(transaction)
        removeDuplicateTransactions()
        NotificationService.shared.checkLargeTransaction(transaction)
        checkBalanceAlerts()
        checkBudgetAlerts()
        
        guard let householdId = currentHouseholdId else { return }
        Task {
            do {
                try await firestoreService.addTransaction(
                    householdId: householdId,
                    transaction: transaction,
                    currency: CurrencyManager.shared.currencyCode
                )
            } catch {
                print("Failed to add transaction: \(error)")
            }
        }
    }

    // Update an existing transaction
    func updateTransaction(_ transaction: Transaction) {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        if role == "member" && transaction.type == .income {
            transactionNotice = "Members can only edit expense transactions."
            return
        }
        guard let index = transactions.firstIndex(where: { $0.id == transaction.id }) else {
            print("⚠️ Transaction with ID \(transaction.id) not found for update")
            return
        }
        transactions[index] = transaction
        checkBalanceAlerts()
        checkBudgetAlerts()
        
        guard let householdId = currentHouseholdId else { return }
        Task {
            do {
                try await firestoreService.updateTransaction(householdId: householdId, transaction: transaction)
            } catch {
                print("Failed to update transaction: \(error)")
            }
        }
    }

    // Delete a transaction by IndexSet
    func deleteTransaction(at offsets: IndexSet) {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        let deletable = offsets.compactMap { index -> Transaction? in
            let tx = transactions[index]
            if role == "member" && tx.type == .income {
                return nil
            }
            return tx
        }
        if deletable.isEmpty && !offsets.isEmpty {
            transactionNotice = "Members can only delete expense transactions."
        }
        let ids = deletable.map { $0.id }
        transactions.remove(atOffsets: offsets)
        checkBalanceAlerts()
        checkBudgetAlerts()
        
        guard let householdId = currentHouseholdId else { return }
        Task {
            for id in ids {
                try? await firestoreService.deleteTransaction(householdId: householdId, transactionId: id)
            }
        }
    }
    
    // Delete a single transaction by object
    func deleteTransaction(transaction: Transaction) {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        if role == "member" && transaction.type == .income {
            transactionNotice = "Members can only delete expense transactions."
            return
        }
        if let index = transactions.firstIndex(where: { $0.id == transaction.id }) {
            transactions.remove(at: index)
            checkBalanceAlerts()
            checkBudgetAlerts()
            
            guard let householdId = currentHouseholdId else { return }
            Task {
                try? await firestoreService.deleteTransaction(householdId: householdId, transactionId: transaction.id)
            }
        }
    }

    // Delete a single transaction by object (alias for compatibility)
    func deleteTransaction(_ transaction: Transaction) {
        deleteTransaction(transaction: transaction)
    }
    
    // Reset all persisted financial data (transactions and budgets)
    func resetData() {
        transactions = []
        budgets = [:]
        monthlyBudget = 0.0
        checkBalanceAlerts()
        checkBudgetAlerts()
    }
    
    // Save changes back to JSON
    private func saveBudgets() {
        guard let householdId = currentHouseholdId else { return }
        Task {
            for (category, amount) in budgets {
                try? await firestoreService.setBudget(householdId: householdId, amount: amount, category: category)
            }
        }
    }
    
    // MARK: - Monthly Budget Management
    
    func setMonthlyBudget(_ amount: Double) {
        let sanitized = max(0, amount)
        let maxIncome = max(0, totalIncome)
        let applied = min(sanitized, maxIncome)
        if sanitized > maxIncome {
            budgetNotice = "Monthly budget can't exceed total income for this month."
        }
        monthlyBudget = applied
        enforceMonthlyBudgetLimit()
        saveMonthlyBudget()
    }
    
    var monthlyBudgetRemaining: Double {
        monthlyBudget - totalExpense
    }
    
    private func loadMonthlyBudget() async {
        guard let householdId = currentHouseholdId else { return }
        do {
            let amount = try await firestoreService.getMonthlyBudget(
                householdId: householdId,
                date: selectedMonth
            )
            monthlyBudget = amount
        } catch {
            print("Failed to load monthly budget: \(error)")
        }
    }
    
    private func saveMonthlyBudget() {
        guard let householdId = currentHouseholdId else { return }
        Task {
            do {
                try await firestoreService.setMonthlyBudget(
                    householdId: householdId,
                    amount: monthlyBudget,
                    currency: CurrencyManager.shared.currencyCode,
                    date: selectedMonth
                )
            } catch {
                print("Failed to save monthly budget: \(error)")
            }
        }
    }
    
    // Computed property to calculate total income for selected month
    var totalIncome: Double {
        filteredTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }
    
    // Computed property for total expenses for selected month
    var totalExpense: Double {
        filteredTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }
    
    // Balance for selected month
    var balance: Double {
        totalIncome - totalExpense
    }

    // New properties and methods for BudgetView
    var categories: [String] {
        // Return expense categories for budget management
        TransactionType.expense.categories
    }
    
    func setBudget(for category: String, amount: Double) -> Double {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        if role == "member" {
            budgetNotice = "Only admins can edit budgets."
            return budgets[category] ?? 0
        }
        let sanitized = max(0, amount)
        let maxAllowed = maxAllocatable(for: category)
        let applied = min(sanitized, maxAllowed)
        if applied != sanitized {
            budgetNotice = "Only \(String(format: "%.2f", maxAllowed)) is available to allocate."
        }
        budgets[category] = applied
        saveBudgets()
        return applied
    }

    var totalAllocatedBudget: Double {
        budgets.values.reduce(0, +)
    }

    var remainingBudgetToAllocate: Double {
        max(0, monthlyBudget - totalAllocatedBudget)
    }

    func maxAllocatable(for category: String) -> Double {
        let current = budgets[category] ?? 0
        let remainingExcludingCurrent = max(0, monthlyBudget - (totalAllocatedBudget - current))
        return remainingExcludingCurrent
    }

    private func enforceMonthlyBudgetLimit() {
        let total = totalAllocatedBudget
        guard total > monthlyBudget, total > 0 else { return }
        let factor = monthlyBudget / total
        var adjusted = budgets.mapValues { roundToTwo($0 * factor) }
        adjusted = normalizeBudgets(adjusted, target: monthlyBudget)
        budgets = adjusted
        budgetNotice = "Category budgets were adjusted to fit the new monthly budget."
        saveBudgets()
    }

    private func normalizeBudgets(_ values: [String: Double], target: Double) -> [String: Double] {
        var result = values
        let sum = result.values.reduce(0, +)
        let diff = roundToTwo(target - sum)
        guard diff != 0 else { return result }
        let sortedKeys = result.keys.sorted { (result[$0] ?? 0) > (result[$1] ?? 0) }
        for key in sortedKeys {
            guard diff != 0 else { break }
            let current = result[key] ?? 0
            let next = roundToTwo(current + diff)
            if next >= 0 {
                result[key] = next
                break
            }
        }
        return result
    }

    private func roundToTwo(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    func budgetRemaining(for category: String) -> Double {
        let budget = budgets[category] ?? 0
        let expenses = filteredTransactions
            .filter { $0.category == category && $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
        return budget - expenses
    }

    func spendingRatio(for category: String) -> Double {
        let budget = budgets[category] ?? 0
        let expenses = filteredTransactions
            .filter { $0.category == category && $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
        return budget > 0 ? expenses / budget : 0
    }
    
    // MARK: - New Computed Properties for StatsPage
    
    // Groups expenses by category for selected month
    var expenseCategories: [ExpenseCategory] {
        let expenses = filteredTransactions.filter { $0.type == .expense }
        let grouped = Dictionary(grouping: expenses) { $0.category }
        return grouped.map { category, transactions in
            ExpenseCategory(
                category: category,
                amount: transactions.reduce(0) { $0 + $1.amount }
            )
        }.sorted { $0.amount > $1.amount }
    }

    // Groups transactions by month
    var monthlyFinancialData: [MonthlyData] {
        let calendar = Calendar.current
        let groupedByMonth = Dictionary(grouping: transactions) { transaction -> Date in
            let components = calendar.dateComponents([.year, .month], from: transaction.date)
            return calendar.date(from: components)!
        }
        
        return groupedByMonth.map { (key, value) in
            let income = value.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let expense = value.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            return MonthlyData(month: key, income: income, expense: expense)
        }.sorted { $0.month < $1.month }
    }
    
    // MARK: - New Computed Properties for Home Page
    
    var totalBudget: Double {
        budgets.values.reduce(0, +)
    }
    
    var totalBudgetRemaining: Double {
        budgets.keys.reduce(0) { total, category in
            total + budgetRemaining(for: category)
        }
    }
    
    // MARK: - Monthly Calculations for HomePage
    
    func monthlyIncome(for date: Date) -> Double {
        let calendar = Calendar.current
        return transactions
            .filter { $0.type == .income && calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }
    
    func monthlyExpense(for date: Date) -> Double {
        let calendar = Calendar.current
        return transactions
            .filter { $0.type == .expense && calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }
    
    func monthlyBalance(for date: Date) -> Double {
        monthlyIncome(for: date) - monthlyExpense(for: date)
    }
    
    // MARK: - New Functions for Monthly Review
    
    func dailyFinancialData(for month: Date) -> [DailyData] {
        let calendar = Calendar.current
        let filteredTransactions = transactions.filter { transaction in
            calendar.isDate(transaction.date, equalTo: month, toGranularity: .month)
        }.sorted { $0.date < $1.date }

        var dailyData: [DailyData] = []
        var runningBalance = 0.0

        for transaction in filteredTransactions {
            if transaction.type == .income {
                runningBalance += transaction.amount
            } else {
                runningBalance -= transaction.amount
            }
            
            let dateComponents = calendar.dateComponents([.year, .month, .day], from: transaction.date)
            let date = calendar.date(from: dateComponents)!
            
            if let existingDataIndex = dailyData.firstIndex(where: { calendar.isDate($0.date, equalTo: date, toGranularity: .day) }) {
                dailyData[existingDataIndex] = DailyData(date: date, balance: runningBalance)
            } else {
                dailyData.append(DailyData(date: date, balance: runningBalance))
            }
        }
        
        return dailyData
    }
    
    // MARK: - Daily Financial Data for StatsPage
    
    var dailyFinancialData: [DailyData] {
        let calendar = Calendar.current
        let monthStart = calendar.startOfMonth(for: selectedMonth)
        let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? selectedMonth
        
        var dailyData: [DailyData] = []
        var currentDate = monthStart
        
        while currentDate < monthEnd {
            let dayTransactions = filteredTransactions.filter { transaction in
                calendar.isDate(transaction.date, equalTo: currentDate, toGranularity: .day)
            }
            
            let dayExpenses = dayTransactions
                .filter { $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
            
            dailyData.append(DailyData(date: currentDate, balance: dayExpenses))
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return dailyData
    }
    
    // MARK: - Notification Methods
    
    private func checkBalanceAlerts() {
        NotificationService.shared.checkLowBalance(balance)
    }
    
    private func checkBudgetAlerts() {
        for category in categories {
            let spent = filteredTransactions
                .filter { $0.category == category && $0.type == .expense }
                .reduce(0) { $0 + $1.amount }
            let budget = budgets[category] ?? 0
            
            if budget > 0 {
                NotificationService.shared.checkBudgetAlerts(for: category, spent: spent, budget: budget)
            }
        }
    }
    
    func checkWeeklySummary() {
        NotificationService.shared.checkWeeklySummary(transactions: transactions)
    }
    
    func updateDateRange(start: Date, end: Date) {
        // This method can be used to filter transactions by date range
        // For now, we'll update the selectedMonth to the start date
        selectedMonth = start
    }
}

// MARK: - Data Models for Charts
struct ExpenseCategory: Identifiable {
    let id = UUID()
    let category: String
    let amount: Double
}

// MARK: - Calendar Extensions
extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let components = dateComponents([.year, .month], from: date)
        return self.date(from: components) ?? date
    }
}