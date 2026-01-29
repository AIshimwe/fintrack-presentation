//
//  TransactionsPage.swift
//  FinTrack
//

import SwiftUI

struct TransactionsPage: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @State private var searchText = ""
    @State private var selectedFilter: TransactionFilter = .all
    @State private var selectedTransaction: Transaction? = nil
    
    enum TransactionFilter: String, CaseIterable {
        case all = "all"
        case income = "income"
        case expense = "expense"
        
        var icon: String {
            switch self {
            case .all: return "list.bullet"
            case .income: return "arrow.down.circle.fill"
            case .expense: return "arrow.up.circle.fill"
            }
        }
        
        func color(appStyle: AppTheme) -> Color {
            switch self {
            case .all: return appStyle.accent
            case .income: return appStyle.income
            case .expense: return appStyle.expense
            }
        }
        
        @MainActor
        var localizedName: String {
            switch self {
            case .all: return TranslationKeys.Transactions.allTransactions.localized
            case .income: return TranslationKeys.Transactions.income.localized
            case .expense: return TranslationKeys.Transactions.expense.localized
            }
        }
    }
    
    var body: some View {
        ZStack {
            appStyle.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Banking Header
                BankingHeader(
                    title: TranslationKeys.Dashboard.transactions.localized,
                    showNotification: true,
                    notificationCount: notificationVM.unreadCount,
                    onNotificationTap: { notificationVM.isPresented = true }
                )
                
                // Main Content
                if isDesktopLayout {
                    desktopContent
                } else {
                    ScrollView {
                        AdaptivePageContainer {
                            VStack(spacing: 0) {
                            // Filter Buttons (Banking App Style)
                            HStack(spacing: 0) {
                                ForEach(TransactionFilter.allCases, id: \.self) { filter in
                                    Button(action: { selectedFilter = filter }) {
                                        Text(filter.localizedName)
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(selectedFilter == filter ? .white : appStyle.primary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 16)
                                            .background(
                                                selectedFilter == filter ?
                                                appStyle.primary : Color.clear
                                            )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .background(appStyle.cardBackground)
                            .overlay(
                                Rectangle()
                                    .frame(height: 1)
                                    .foregroundColor(appStyle.textTertiary.opacity(0.3)),
                                alignment: .bottom
                            )
                        
                        // Search Bar
                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(appStyle.textSecondary)
                            
                            TextField(TranslationKeys.Transactions.searchTransactions.localized, text: $searchText)
                                .font(.custom("Poppins-Regular", size: 16))
                                .foregroundColor(appStyle.textPrimary)
                                .tint(appStyle.accent)
                            
                            if !searchText.isEmpty {
                                Button(action: { searchText = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(appStyle.textSecondary)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(appStyle.cardBackground)
                        
                        // Transactions List
                        if filteredTransactions.isEmpty {
                            VStack(spacing: 20) {
                                Spacer()
                                
                                Image(systemName: "tray")
                                    .font(.system(size: 64))
                                    .foregroundColor(appStyle.textTertiary)
                                
                                VStack(spacing: 8) {
                                    Text(TranslationKeys.Transactions.noTransactionsFound.localized)
                                        .font(.custom("Poppins-SemiBold", size: 18))
                                        .foregroundColor(.primary)
                                    
                                    Text(TranslationKeys.Transactions.tryAdjustingSearch.localized)
                                        .font(.custom("Poppins-Regular", size: 14))
                                        .foregroundColor(appStyle.textSecondary)
                                        .multilineTextAlignment(.center)
                                }
                                
                                Spacer()
                            }
                            .padding()
                            .frame(maxWidth: .infinity, minHeight: 300)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                                    VStack(alignment: .leading, spacing: 0) {
                                        // Date Header
                                        HStack {
                                            Text(date, style: .date)
                                                .font(.custom("Poppins-SemiBold", size: 16))
                                                .foregroundColor(appStyle.textPrimary)
                                            
                                            Spacer()
                                            
                                            Text(currencyManager.format(amount: groupedTransactions[date]?.reduce(0) { $0 + $1.amount } ?? 0))
                                                .font(.custom("Poppins-SemiBold", size: 16))
                                                .foregroundColor(appStyle.textPrimary)
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 12)
                                        .background(appStyle.surface)
                                        
                                        // Transactions for this date
                                        ForEach(groupedTransactions[date] ?? []) { transaction in
                                            TransactionRow(transaction: transaction) {
                                                selectedTransaction = transaction
                                            }
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 8)
                                            .background(appStyle.cardBackground)
                                        }
                                    }
                                }
                            }
                            }
                        }
                    }
                    .background(appStyle.background)
                }
            }
        }
        }
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailView(transaction: transaction) {
                selectedTransaction = nil
            }
            .environmentObject(txVM)
            .environmentObject(currencyManager)
        }
    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(alignment: .top, spacing: 16) {
                transactionPanel(
                    title: TranslationKeys.Transactions.allTransactions.localized,
                    transactions: filteredTransactions
                )
                transactionPanel(
                    title: TranslationKeys.Transactions.income.localized,
                    transactions: filteredTransactions.filter { $0.type == .income }
                )
                transactionPanel(
                    title: TranslationKeys.Transactions.expense.localized,
                    transactions: filteredTransactions.filter { $0.type == .expense }
                )
            }
            .padding(16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }

    private func transactionPanel(title: String, transactions: [Transaction]) -> some View {
        DesktopPanel(title: title) {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(appStyle.textSecondary)
                    TextField(TranslationKeys.Transactions.searchTransactions.localized, text: $searchText)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textPrimary)
                        .tint(appStyle.accent)
                }
                .padding(10)
                .background(appStyle.surface)
                .cornerRadius(10)

                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(grouped(transactions).keys.sorted(by: >), id: \.self) { date in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(date, style: .date)
                                    .font(.custom("Poppins-SemiBold", size: 14))
                                    .foregroundColor(appStyle.textSecondary)

                                ForEach(grouped(transactions)[date] ?? []) { transaction in
                                    TransactionRow(transaction: transaction) {
                                        selectedTransaction = transaction
                                    }
                                    .background(appStyle.cardBackground)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var filteredTransactions: [Transaction] {
        var transactions = txVM.filteredTransactions
        
        // Apply search filter
        if !searchText.isEmpty {
            transactions = transactions.filter { transaction in
                transaction.category.localizedCaseInsensitiveContains(searchText) ||
                transaction.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply type filter
        switch selectedFilter {
        case .all:
            break
        case .income:
            transactions = transactions.filter { $0.type == .income }
        case .expense:
            transactions = transactions.filter { $0.type == .expense }
        }
        
        return transactions.sorted { $0.date > $1.date }
    }
    
    private var groupedTransactions: [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    private func grouped(_ transactions: [Transaction]) -> [Date: [Transaction]] {
        Dictionary(grouping: transactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }
    
    // MARK: - Actions
    private func deleteTransactions(offsets: IndexSet) {
        let transactionsToDelete = offsets.map { filteredTransactions[$0] }
        for transaction in transactionsToDelete {
            txVM.deleteTransaction(transaction)
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction
    let onTap: () -> Void
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Transaction Icon (Banking App Style)
                ZStack {
                    Circle()
                        .fill(transaction.type == .income ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: transaction.type == .income ? "arrow.down" : "arrow.up")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(transaction.type == .income ? .green : .red)
                }
                
                // Transaction Details
                VStack(alignment: .leading, spacing: 2) {
                    Text(transaction.localizedCategory)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                        .lineLimit(1)
                    
                    if !transaction.notes.isEmpty {
                        Text(transaction.notes)
                            .font(.custom("Poppins-Regular", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                            .lineLimit(1)
                    }
                    
                    Text(transaction.date, style: .time)
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textTertiary)
                }
                
                Spacer()
                
                // Amount (Banking App Style)
                HStack(spacing: 4) {
                    Text(transaction.type == .income ? "+" : "-")
                        .font(.custom("Poppins-SemiBold", size: 16))
                    Text(currencyManager.format(amount: transaction.amount))
                        .font(.custom("Poppins-SemiBold", size: 16))
                }
                .foregroundColor(transaction.type == .income ? .green : .red)
            }
            .padding(.vertical, 12)
            .background(appStyle.cardBackground)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Transaction Detail View
struct TransactionDetailView: View {
    let transaction: Transaction
    let onDismiss: () -> Void
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var isEditing = false
    @State private var editedTransaction: Transaction
    
    init(transaction: Transaction, onDismiss: @escaping () -> Void) {
        self.transaction = transaction
        self.onDismiss = onDismiss
        self._editedTransaction = State(initialValue: transaction)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        transactionHeader
                        transactionDetails
                        actionButtons
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
                .focusable(true)
            }
            .navigationTitle(TranslationKeys.Transactions.transactionDetails.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(TranslationKeys.Transactions.close.localized) {
                        onDismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            EditTransactionView(transaction: $editedTransaction) {
                isEditing = false
                // Update the transaction in the view model
                txVM.updateTransaction(editedTransaction)
            }
            .environmentObject(txVM)
            .environmentObject(currencyManager)
        }
    }
    
    private var transactionHeader: some View {
        VStack(spacing: 16) {
            Circle()
                .fill((transaction.type == .income ? appStyle.income : appStyle.expense).opacity(0.1))
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: transaction.type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                        .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
                        .font(.system(size: 40))
                )
            
            VStack(spacing: 8) {
                Text(transaction.category)
                    .font(.custom("Poppins-Bold", size: 24))
                    .foregroundColor(appStyle.textPrimary)
                
                Text(transaction.type.rawValue.capitalized)
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
            }
            
            HStack(spacing: 4) {
                Text(currencyManager.format(amount: transaction.amount))
                    .font(.custom("Poppins-Bold", size: 32))
            }
            .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
    
    private var transactionDetails: some View {
        VStack(spacing: 16) {
            Text(TranslationKeys.Transactions.transactionDetails.localized)
                .font(.custom("Poppins-SemiBold", size: 20))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                DetailRow(title: TranslationKeys.Transactions.date.localized, value: transaction.date.formatted(date: .abbreviated, time: .omitted))
                DetailRow(title: TranslationKeys.Transactions.category.localized, value: transaction.category)
                DetailRow(title: TranslationKeys.Transactions.type.localized, value: transaction.type.rawValue.capitalized)
                DetailRow(title: TranslationKeys.Transactions.amount.localized, value: currencyManager.format(amount: transaction.amount))
                
                if !transaction.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(TranslationKeys.Transactions.notes.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        
                        Text(transaction.notes)
                            .font(.custom("Poppins-Regular", size: 16))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding()
                    .background(appStyle.surface)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { isEditing = true }) {
                HStack(spacing: 12) {
                    Image(systemName: "pencil")
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text(TranslationKeys.Transactions.editTransaction.localized)
                        .font(.custom("Poppins-SemiBold", size: 16))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(appStyle.accent)
                )
                .shadow(color: appStyle.accent.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .disabled(!canModifyTransactions)
            
            Button(action: deleteTransaction) {
                HStack(spacing: 12) {
                    Image(systemName: "trash")
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text(TranslationKeys.Transactions.deleteTransaction.localized)
                        .font(.custom("Poppins-SemiBold", size: 16))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(appStyle.error)
                )
                .shadow(color: appStyle.error.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .disabled(!canModifyTransactions)
        }
    }
    
    private func deleteTransaction() {
        txVM.deleteTransaction(transaction)
        onDismiss()
    }

    private var canModifyTransactions: Bool {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        return role.isEmpty || role == "admin" || role == "member"
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        HStack {
            Text(title)
                .font(.custom("Poppins-Medium", size: 14))
                .foregroundColor(appStyle.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.custom("Poppins-SemiBold", size: 16))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Edit Transaction View
struct EditTransactionView: View {
    @Binding var transaction: Transaction
    let onSave: () -> Void
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) private var dismiss
    
    @State private var type: TransactionType
    @State private var amount = ""
    @State private var category = ""
    @State private var date = Date()
    @State private var notes = ""
    
    init(transaction: Binding<Transaction>, onSave: @escaping () -> Void) {
        self._transaction = transaction
        self.onSave = onSave
        self._type = State(initialValue: transaction.wrappedValue.type)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        TransactionTypeSelector(type: $type, appStyle: appStyle)
                        AmountField(amount: $amount, appStyle: appStyle)
                        CategoryField(category: $category, type: type, appStyle: appStyle)
                        DateField(date: $date, appStyle: appStyle)
                        NotesField(notes: $notes, appStyle: appStyle)
                        SaveButton(canSave: canSave, appStyle: appStyle, action: saveTransaction)
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle(TranslationKeys.Transactions.editTransaction.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(TranslationKeys.Common.cancel.localized) {
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
            .onAppear {
                loadTransactionData()
            }
        }
    }
    
    private var canSave: Bool {
        !amount.isEmpty && !category.isEmpty
    }
    
    private func loadTransactionData() {
        type = transaction.type
        amount = String(format: "%.2f", transaction.amount)
        category = transaction.category
        date = transaction.date
        notes = transaction.notes
    }
    
    private func saveTransaction() {
        let formatter = NumberFormatter()
        formatter.locale = .current
        formatter.numberStyle = .decimal
        
        guard let number = formatter.number(from: amount) else { return }
        let doubleAmount = number.doubleValue
        
        // Update the binding by creating a new Transaction
        var updatedTransaction = Transaction(
            id: transaction.id,
            type: type,
            amount: doubleAmount,
            category: category,
            date: date,
            notes: notes
        )
        updatedTransaction.ownerEmail = transaction.ownerEmail
        transaction = updatedTransaction
        
        onSave()
        dismiss()
    }
}

#Preview {
    TransactionsPage()
        .environmentObject(TransactionViewModel())
        .environment(\.appStyle, .light)
}
