//
//  BudgetPage.swift
//  FinTrack
//
//  Created by Agasaro Auca on 30/07/2025.
//

import SwiftUI

struct BudgetPage: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @State private var monthlyBudget: String = ""
    @State private var categoryBudgets: [String: Double] = [:]
    @State private var showingAddBudget = false
    @State private var showBudgetAlert = false
    @State private var budgetAlertMessage = ""
    
    var body: some View {
        BudgetPageContainer(
            appStyle: appStyle,
            content: mainContent,
            showBudgetAlert: $showBudgetAlert,
            budgetAlertMessage: budgetAlertMessage
        )
            // Let the system handle back-swipe; avoid full-screen custom drag competing with scroll
            .onAppear {
                loadBudgets()
                
                // Configure navigation bar appearance
                let appearance = UINavigationBarAppearance()
                appearance.configureWithOpaqueBackground()
                appearance.backgroundColor = UIColor(appStyle.headerBackground)
                let titleColor = UIColor(appStyle.textPrimary)
                appearance.titleTextAttributes = [
                    .foregroundColor: titleColor,
                    .font: UIFont(name: "Poppins-SemiBold", size: 18) ?? UIFont.systemFont(ofSize: 18)
                ]
                appearance.largeTitleTextAttributes = [
                    .foregroundColor: titleColor,
                    .font: UIFont(name: "Poppins-SemiBold", size: 24) ?? UIFont.systemFont(ofSize: 24)
                ]
                
                UINavigationBar.appearance().standardAppearance = appearance
                UINavigationBar.appearance().scrollEdgeAppearance = appearance
                UINavigationBar.appearance().compactAppearance = appearance
            }
            .onChange(of: txVM.budgets) {
                loadBudgets()
            }
            .onChange(of: txVM.monthlyBudget) {
                loadBudgets()
            }
            .onChange(of: txVM.budgetNotice) {
                showBudgetNoticeIfNeeded()
            }
            .alert("Budget Update", isPresented: $showBudgetAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(budgetAlertMessage)
            }
    }

    private var mainContent: AnyView {
        isDesktopLayout ? AnyView(desktopContent) : AnyView(mobileContent)
    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var mobileContent: some View {
        BudgetMobileContent(
            monthlyBudget: $monthlyBudget,
            categoryBudgets: $categoryBudgets,
            canEdit: canEdit,
            secondaryLabelColor: secondaryLabelColor,
            expenseCategoriesUsed: expenseCategoriesUsed,
            spentInCategory: spentInCategory,
            onSaveMonthlyBudget: saveMonthlyBudget,
            onBudgetChange: { category, newBudget in
                let applied = txVM.setBudget(for: category, amount: newBudget)
                categoryBudgets[category] = applied
                showBudgetNoticeIfNeeded()
            }
        )
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 16) {
                    monthlyBudgetPanel
                    budgetSummaryPanel
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                categoryBudgetsPanel
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }

    private var monthlyBudgetPanel: some View {
        DesktopPanel(title: TranslationKeys.Budget.monthlyBudget.localized) {
            VStack(spacing: 16) {
                Text(TranslationKeys.Budget.setMonthlyBudget.localized)
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(secondaryLabelColor)

                HStack(spacing: 8) {
                    TextField("0", text: $monthlyBudget)
                        .font(.custom("Poppins-Bold", size: 24))
                        .foregroundColor(.primary)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.leading)
                        .disabled(!canEdit)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(appStyle.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(appStyle.accent.opacity(0.3), lineWidth: 1)
                        )
                )

                HStack {
                    Text("Available to allocate:")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    Spacer()
                    Text(currencyManager.format(amount: txVM.remainingBudgetToAllocate))
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundColor(txVM.remainingBudgetToAllocate > 0 ? appStyle.success : appStyle.error)
                }

                Button(action: saveMonthlyBudget) {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text(TranslationKeys.Budget.saveBudget.localized)
                            .font(.custom("Poppins-SemiBold", size: 16))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(appStyle.accent)
                    )
                }
                .disabled(!canEdit)

                if !canEdit {
                    Text("Only admins can edit budgets.")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                }
            }
        }
    }

    private var budgetSummaryPanel: some View {
        DesktopPanel(title: TranslationKeys.Budget.budgetSummary.localized) {
            HStack(spacing: 16) {
                VStack(spacing: 6) {
                    Text(TranslationKeys.Budget.totalBudget.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    Text(currencyManager.format(amount: txVM.monthlyBudget))
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 6) {
                    Text(TranslationKeys.Budget.spent.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    Text(currencyManager.format(amount: txVM.totalExpense))
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(appStyle.expense)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 6) {
                    Text(TranslationKeys.Budget.remaining.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    Text(currencyManager.format(amount: txVM.monthlyBudgetRemaining))
                        .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(txVM.monthlyBudgetRemaining >= 0 ? appStyle.success : appStyle.error)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var categoryBudgetsPanel: some View {
        DesktopPanel(title: TranslationKeys.Budget.categoryBudgets.localized) {
            ScrollView {
                if expenseCategoriesUsed.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.pie")
                            .font(.system(size: 40))
                            .foregroundColor(appStyle.textTertiary)
                        Text(TranslationKeys.Budget.noExpensesRecorded.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        Text(TranslationKeys.Budget.addExpenseTransactions.localized)
                            .font(.custom("Poppins-Regular", size: 12))
                            .foregroundColor(appStyle.textTertiary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 20)
                } else {
                    VStack(spacing: 12) {
                        ForEach(expenseCategoriesUsed, id: \.self) { category in
                            CategoryBudgetCard(
                                category: category,
                                budget: categoryBudgets[category] ?? 0,
                                spent: spentInCategory(category),
                                maxAllowed: txVM.maxAllocatable(for: category),
                                onBudgetChange: { newBudget in
                                    let applied = txVM.setBudget(for: category, amount: newBudget)
                                    categoryBudgets[category] = applied
                                    showBudgetNoticeIfNeeded()
                                }
                            )
                            .allowsHitTesting(canEdit)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var expenseCategoriesUsed: [String] {
        let categories = Set(txVM.filteredTransactions
            .filter { $0.type == .expense }
            .map { $0.category }
        )
        return Array(categories).sorted()
    }
    
    // MARK: - Helper Functions
    private func spentInCategory(_ category: String) -> Double {
        txVM.filteredTransactions
            .filter { $0.type == .expense && $0.category == category }
            .reduce(0) { $0 + $1.amount }
    }
    
    private func loadBudgets() {
        monthlyBudget = String(format: "%.2f", txVM.monthlyBudget)

        // Merge persisted budgets with any categories used in expenses
        var merged = txVM.budgets
        for category in expenseCategoriesUsed {
            if merged[category] == nil {
                merged[category] = 0
            }
        }
        categoryBudgets = merged
    }
    
    private func saveMonthlyBudget() {
        let formatter = NumberFormatter()
        formatter.locale = .current
        formatter.numberStyle = .decimal
        
        guard let number = formatter.number(from: monthlyBudget) else { return }
        let doubleAmount = number.doubleValue
        
        txVM.setMonthlyBudget(doubleAmount)
        showBudgetNoticeIfNeeded()
    }

    private var canEdit: Bool {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        return role.isEmpty || role == "admin"
    }
    
    private func saveBudgets() {
        for (category, amount) in categoryBudgets {
            let applied = txVM.setBudget(for: category, amount: amount)
            categoryBudgets[category] = applied
        }
        showBudgetNoticeIfNeeded()
    }

    private func showBudgetNoticeIfNeeded() {
        guard let notice = txVM.budgetNotice, !notice.isEmpty else { return }
        budgetAlertMessage = notice
        showBudgetAlert = true
        txVM.budgetNotice = nil
    }
    
    private var secondaryLabelColor: Color {
        colorScheme == .dark ? appStyle.textPrimary.opacity(0.85) : appStyle.textSecondary
    }
}

struct BudgetPageContainer: View {
    let appStyle: AppTheme
    let content: AnyView
    @Binding var showBudgetAlert: Bool
    let budgetAlertMessage: String

    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                content
                    .focusable(true)
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {}) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(appStyle.accent)
                    }
                    .opacity(0)
                }
            }
        }
    }
}

struct BudgetMobileContent: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.appStyle) var appStyle

    @Binding var monthlyBudget: String
    @Binding var categoryBudgets: [String: Double]
    let canEdit: Bool
    let secondaryLabelColor: Color
    let expenseCategoriesUsed: [String]
    let spentInCategory: (String) -> Double
    let onSaveMonthlyBudget: () -> Void
    let onBudgetChange: (String, Double) -> Void

    var body: some View {
        ScrollView {
            AdaptivePageContainer {
                VStack(spacing: 24) {
                    monthlyBudgetSection
                    summarySection
                    categoryBudgetsSection
                    Spacer(minLength: 40)
                }
                .padding()
            }
        }
    }

    private var monthlyBudgetSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Budget.monthlyBudget.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }

            VStack(spacing: 16) {
                VStack(spacing: 12) {
                    Text(TranslationKeys.Budget.setMonthlyBudget.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(secondaryLabelColor)

                    HStack(spacing: 8) {
                        TextField("0", text: $monthlyBudget)
                            .font(.custom("Poppins-Bold", size: 24))
                            .foregroundColor(.primary)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.leading)
                            .disabled(!canEdit)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(appStyle.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(appStyle.accent.opacity(0.3), lineWidth: 2)
                            )
                    )

                    HStack {
                        Text("Available to allocate:")
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(secondaryLabelColor)
                        Spacer()
                        Text(currencyManager.format(amount: txVM.remainingBudgetToAllocate))
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundColor(txVM.remainingBudgetToAllocate > 0 ? appStyle.success : appStyle.error)
                    }
                }

                Button(action: onSaveMonthlyBudget) {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .fontWeight(.semibold)
                        Text(TranslationKeys.Budget.saveBudget.localized)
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
                .disabled(!canEdit)

                if !canEdit {
                    Text("Only admins can edit budgets.")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var summarySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Budget.budgetSummary.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }

            HStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(TranslationKeys.Budget.totalBudget.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    HStack(spacing: 4) {
                        Text(currencyManager.format(amount: txVM.monthlyBudget))
                            .font(.custom("Poppins-Bold", size: 20))
                    }
                    .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 8) {
                    Text(TranslationKeys.Budget.spent.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    HStack(spacing: 4) {
                        Text(currencyManager.format(amount: txVM.totalExpense))
                            .font(.custom("Poppins-Bold", size: 20))
                    }
                    .foregroundColor(appStyle.expense)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 8) {
                    Text(TranslationKeys.Budget.remaining.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(secondaryLabelColor)
                    HStack(spacing: 4) {
                        Text(currencyManager.format(amount: txVM.monthlyBudgetRemaining))
                            .font(.custom("Poppins-Bold", size: 20))
                    }
                    .foregroundColor(txVM.monthlyBudgetRemaining >= 0 ? appStyle.success : appStyle.error)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var categoryBudgetsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Budget.categoryBudgets.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }

            if expenseCategoriesUsed.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 48))
                        .foregroundColor(appStyle.textTertiary)
                    Text(TranslationKeys.Budget.noExpensesRecorded.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textSecondary)
                    Text(TranslationKeys.Budget.addExpenseTransactions.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 16) {
                    ForEach(expenseCategoriesUsed, id: \.self) { category in
                        CategoryBudgetCard(
                            category: category,
                            budget: categoryBudgets[category] ?? 0,
                            spent: spentInCategory(category),
                            maxAllowed: txVM.maxAllocatable(for: category),
                            onBudgetChange: { newBudget in
                                onBudgetChange(category, newBudget)
                            }
                        )
                        .allowsHitTesting(canEdit)
                    }
                }
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct CategoryBudgetCard: View {
    let category: String
    let budget: Double
    let spent: Double
    let maxAllowed: Double
    let onBudgetChange: (Double) -> Void
    
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.colorScheme) private var colorScheme
    @State private var isEditing = false
    @State private var budgetText = ""
    
    private var progress: Double {
        guard budget > 0 else { return 0 }
        return min(spent / budget, 1.0)
    }
    
    private var remaining: Double {
        budget - spent
    }
    
    var body: some View {
                        VStack(spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(category)
                        .font(.custom("Poppins-SemiBold", size: 18))
                        .foregroundColor(.primary)
                    
                    Text("\(TranslationKeys.Budget.budgetAmount.localized.capitalized): \(currencyManager.format(amount: budget))")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(detailLabelColor)
                }
                
                Spacer()
                
                Button(action: { isEditing.toggle() }) {
                    Image(systemName: "pencil")
                        .font(.title3)
                        .foregroundColor(appStyle.accent)
                }
            }
            
            // Progress Bar
            VStack(spacing: 8) {
                HStack {
                    Text("Spent")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(detailLabelColor)
                    Spacer()
                    Text(currencyManager.format(amount: spent))
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundColor(appStyle.expense)
                }
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: progress > 1.0 ? appStyle.error : appStyle.accent))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                    .animation(.easeInOut(duration: 0.3), value: progress)
                
                HStack {
                    Text("Remaining")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(detailLabelColor)
                    Spacer()
                    Text(currencyManager.format(amount: remaining))
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundColor(remaining >= 0 ? appStyle.success : appStyle.error)
                }
            }
            
            // Edit Budget Input
            if isEditing {
                VStack(spacing: 12) {
                    Text("Set budget for \(category)")
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(detailLabelColor)
                    
                    HStack {
                        Text("Max: \(currencyManager.format(amount: maxAllowed))")
                            .font(.custom("Poppins-Regular", size: 12))
                            .foregroundColor(detailLabelColor)
                        Spacer()
                    }
                    
                    HStack(spacing: 8) {
                        TextField("0.00", text: $budgetText)
                            .font(.custom("Poppins-Bold", size: 18))
                            .foregroundColor(.primary)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(appStyle.surface)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(appStyle.accent.opacity(0.3), lineWidth: 1)
                            )
                    )
                    
                    HStack(spacing: 12) {
                        Button(action: {
                            isEditing = false
                            budgetText = String(format: "%.2f", budget)
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "xmark")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                Text("Cancel")
                                    .font(.custom("Poppins-Medium", size: 14))
                            }
                            .foregroundColor(appStyle.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(appStyle.surface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(appStyle.textTertiary, lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            let formatter = NumberFormatter()
                            formatter.locale = .current
                            formatter.numberStyle = .decimal
                            
                            if let number = formatter.number(from: budgetText) {
                                onBudgetChange(number.doubleValue)
                            }
                            isEditing = false
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                Text("Save")
                                    .font(.custom("Poppins-Medium", size: 14))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(appStyle.accent)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .padding()
        .background(appStyle.surface)
        .cornerRadius(16)
        // Remove custom drag gesture that could interfere with vertical scrolling
        .onAppear {
            budgetText = String(format: "%.2f", budget)
        }
        .onChange(of: budget) {
            budgetText = String(format: "%.2f", budget)
        }
    }
    
    private var detailLabelColor: Color {
        colorScheme == .dark ? appStyle.textPrimary.opacity(0.9) : appStyle.textSecondary
    }
}

#Preview {
    BudgetPage()
        .environmentObject(TransactionViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(CurrencyManager.shared)
        .environment(\.appStyle, .light)
}
