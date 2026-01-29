//
//  StatsPage.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import SwiftUI
import Charts

struct StatsPage: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedPeriod: String = "Period"
    
    var body: some View {
        ZStack {
            appStyle.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Banking Header
                BankingHeader(
                    title: TranslationKeys.Stats.title.localized,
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
                        // Period Selection Tabs (Banking App Style)
                        HStack(spacing: 0) {
                            ForEach(["Weekly", "Monthly", "Yearly", "Period"], id: \.self) { period in
                                Button(action: { 
                                    selectedPeriod = period
                                    updateDateRange(for: period)
                                }) {
                                    Text(period)
                                        .font(.custom("Poppins-Medium", size: 16))
                                        .foregroundColor(period == selectedPeriod ? .white : appStyle.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(
                                            period == selectedPeriod ? 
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
                        
                        // Date Range Selector
                        HStack {
                            Button(action: {}) {
                                HStack(spacing: 8) {
                                    Image(systemName: "calendar")
                                        .font(.caption)
                                    Text(startDateString)
                                        .font(.custom("Poppins-Medium", size: 14))
                                }
                                .foregroundColor(appStyle.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(appStyle.primary.opacity(0.1))
                                )
                            }
                            
                            Text("to")
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                            
                            Button(action: {}) {
                                HStack(spacing: 8) {
                                    Image(systemName: "calendar")
                                        .font(.caption)
                                    Text(endDateString)
                                        .font(.custom("Poppins-Medium", size: 14))
                                }
                                .foregroundColor(appStyle.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(appStyle.primary.opacity(0.1))
                                )
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(appStyle.cardBackground)
                        
                        // Income/Expense Summary Bar
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("In. \(currencyManager.format(amount: txVM.totalIncome))")
                                    .font(.custom("Poppins-SemiBold", size: 16))
                                    .foregroundColor(.green)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Exp. \(currencyManager.format(amount: txVM.totalExpense))")
                                    .font(.custom("Poppins-SemiBold", size: 16))
                                    .foregroundColor(.red)
                                    .overlay(
                                        Rectangle()
                                            .frame(height: 2)
                                            .foregroundColor(appStyle.primary),
                                        alignment: .bottom
                                    )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(appStyle.cardBackground)
                        
                        // Expense Breakdown Chart
                        ExpenseCategoryChart(txVM: txVM, appStyle: appStyle)
                        
                        // Category Spending Bar Chart
                        CategorySpendingChart(txVM: txVM, appStyle: appStyle)
                        
                        // Recent Transactions List
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text("Recent Transactions")
                                    .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(appStyle.textPrimary)
                                
                                Spacer()
                                
                                Text("41/43")
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundColor(appStyle.textSecondary)
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(appStyle.surface)
                            
                            LazyVStack(spacing: 0) {
                                ForEach(txVM.filteredTransactions.prefix(10)) { transaction in
                                    StatsTransactionRow(transaction: transaction)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 8)
                                        .background(appStyle.cardBackground)
                                }
                            }
                        }
                        .background(appStyle.cardBackground)
                        
                                Spacer(minLength: 40)
                            }
                        }
                    }
                    .background(appStyle.background)
                }
            }
        }
    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(alignment: .top, spacing: 16) {
                VStack(spacing: 16) {
                    filtersPanel
                    chartsPanel
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                recentTransactionsPanel
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }

    private var filtersPanel: some View {
        DesktopPanel(title: "Filters") {
            VStack(spacing: 12) {
                HStack(spacing: 0) {
                    ForEach(["Weekly", "Monthly", "Yearly", "Period"], id: \.self) { period in
                        Button(action: {
                            selectedPeriod = period
                            updateDateRange(for: period)
                        }) {
                            Text(period)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(period == selectedPeriod ? .white : appStyle.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    period == selectedPeriod
                                    ? appStyle.primary
                                    : Color.clear
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .background(appStyle.cardBackground)
                .cornerRadius(10)

                HStack {
                    Button(action: {}) {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .font(.caption)
                            Text(startDateString)
                                .font(.custom("Poppins-Medium", size: 12))
                        }
                        .foregroundColor(appStyle.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(appStyle.primary.opacity(0.1))
                        )
                    }

                    Text("to")
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)

                    Button(action: {}) {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar")
                                .font(.caption)
                            Text(endDateString)
                                .font(.custom("Poppins-Medium", size: 12))
                        }
                        .foregroundColor(appStyle.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(appStyle.primary.opacity(0.1))
                        )
                    }

                    Spacer()
                }

                HStack {
                    Text("In. \(currencyManager.format(amount: txVM.totalIncome))")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundColor(.green)
                    Spacer()
                    Text("Exp. \(currencyManager.format(amount: txVM.totalExpense))")
                        .font(.custom("Poppins-SemiBold", size: 14))
                        .foregroundColor(.red)
                }
                .padding(.top, 4)
            }
        }
    }

    private var chartsPanel: some View {
        DesktopPanel(title: TranslationKeys.Stats.expensesByCategory.localized) {
            ScrollView {
                VStack(spacing: 16) {
                    ExpenseCategoryChart(txVM: txVM, appStyle: appStyle)
                    CategorySpendingChart(txVM: txVM, appStyle: appStyle)
                }
            }
        }
    }

    private var recentTransactionsPanel: some View {
        DesktopPanel(title: "Recent Transactions") {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(txVM.filteredTransactions.prefix(20)) { transaction in
                        StatsTransactionRow(transaction: transaction)
                            .padding(12)
                            .background(appStyle.surface)
                            .cornerRadius(10)
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var startDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: startDate)
    }
    
    private var endDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: endDate)
    }
    
    private var startDate: Date {
        let now = Date()
        switch selectedPeriod {
        case "Weekly":
            return Calendar.current.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
        case "Monthly":
            return Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
        case "Yearly":
            return Calendar.current.date(byAdding: .year, value: -1, to: now) ?? now
        default: // Period
            return Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
        }
    }
    
    private var endDate: Date {
        return Date()
    }
    
    // MARK: - Methods
    private func updateDateRange(for period: String) {
        // Update the transaction view model's date range based on selected period
        let start = startDate
        let end = endDate
        
        // Filter transactions based on the selected period
        txVM.updateDateRange(start: start, end: end)
    }
}

// MARK: - View Components

struct FinancialSummaryCard: View {
    @ObservedObject var txVM: TransactionViewModel
    let appStyle: AppTheme
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Stats.financialSummary.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                Spacer()
            }
            
            HStack(spacing: 16) {
                // Income
                VStack(spacing: 8) {
                    Circle()
                        .fill(appStyle.income.opacity(0.1))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: "arrow.down.circle.fill")
                                .foregroundColor(appStyle.income)
                                .font(.title)
                        )
                    
                    VStack(spacing: 4) {
                        Text(TranslationKeys.Stats.income.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        Text(currencyManager.format(amount: txVM.totalIncome))
                            .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(appStyle.income)
                    }
                }
                .frame(maxWidth: .infinity)
                
                // Expenses
                VStack(spacing: 8) {
                    Circle()
                        .fill(appStyle.expense.opacity(0.1))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: "arrow.up.circle.fill")
                                .foregroundColor(appStyle.expense)
                                .font(.title)
                        )
                    
                    VStack(spacing: 4) {
                        Text(TranslationKeys.Stats.expenses.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        Text(currencyManager.format(amount: txVM.totalExpense))
                            .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(appStyle.expense)
                    }
                }
                .frame(maxWidth: .infinity)
                
                // Balance
                VStack(spacing: 8) {
                    Circle()
                        .fill(appStyle.accent.opacity(0.1))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Image(systemName: "creditcard.fill")
                                .foregroundColor(appStyle.accent)
                                .font(.title)
                        )
                    
                    VStack(spacing: 4) {
                        Text(TranslationKeys.Stats.balance.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        Text(currencyManager.format(amount: txVM.balance))
                            .font(.custom("Poppins-Bold", size: 18))
                        .foregroundColor(appStyle.textPrimary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct ExpenseCategoryChart: View {
    @ObservedObject var txVM: TransactionViewModel
    let appStyle: AppTheme
    @EnvironmentObject var currencyManager: CurrencyManager
    
    // Exact color palette as specified
    private let categoryPalette: [Color] = [
        Color(hex: "#F05047"), // Dominant Red - largest segment
        Color(hex: "#FFA500"), // Warm Orange - second largest
        Color(hex: "#FFD700"), // Bright Yellow - third segment
        Color(hex: "#FF8C66")  // Light Orange/Red - smallest segment
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Stats.expensesByCategory.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                Spacer()
            }
            
            if txVM.expenseCategories.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 48))
                        .foregroundColor(appStyle.textSecondary)
                    Text(TranslationKeys.Stats.noExpenseData.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textSecondary)
                    Text(TranslationKeys.Stats.addExpenseTransactions.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
            } else {
                // Sort categories by amount (largest first) and calculate total
                let sortedCategories = txVM.expenseCategories.sorted { $0.amount > $1.amount }
                let total = sortedCategories.reduce(0) { $0 + $1.amount }
                
                // Pie Chart with side labels
                HStack(spacing: 20) {
                    // Pie Chart
                    Chart(sortedCategories.enumerated().map { (index, item) in (index, item) }, id: \.1.category) { index, item in
                        SectorMark(
                            angle: .value("Amount", item.amount),
                            innerRadius: .ratio(0.0),
                            angularInset: 1
                        )
                        .foregroundStyle(categoryPalette[index % categoryPalette.count])
                        .cornerRadius(0)
                    }
                    .frame(width: 200, height: 200)
                    .chartLegend(.hidden)
                    
                    // Side Labels
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(sortedCategories.enumerated()), id: \.1.category) { index, item in
                            let percentage = total > 0 && item.amount >= 0 ? (item.amount / total) * 100 : 0
                            let validPercentage = percentage.isFinite ? percentage : 0
                            
                            HStack(spacing: 12) {
                                // Color indicator
                                Circle()
                                    .fill(categoryPalette[index % categoryPalette.count])
                                    .frame(width: 12, height: 12)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.category)
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundColor(appStyle.textPrimary)
                                    
                                    Text("\(currencyManager.format(amount: item.amount)) (\(validPercentage, specifier: "%.1f")%)")
                                        .font(.custom("Poppins-Regular", size: 12))
                                        .foregroundColor(appStyle.textSecondary)
                                }
                                
                                Spacer()
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .focusable(true)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
    
    // Calculate position for external labels
    private func externalLabelPosition(for index: Int, in categories: [ExpenseCategory]) -> CGPoint {
        let total = categories.reduce(0) { $0 + $1.amount }
        
        // Guard against division by zero and invalid values
        guard total > 0, index < categories.count, categories[index].amount >= 0 else {
            return CGPoint(x: 100, y: 100) // Default center position
        }
        
        let startAngle = categories.prefix(index).reduce(0) { $0 + ($1.amount / total) * 360 }
        let segmentAngle = (categories[index].amount / total) * 360
        let midAngle = startAngle + segmentAngle / 2
        
        // Ensure angles are valid
        let validMidAngle = midAngle.isFinite ? midAngle : 0
        let radians = validMidAngle * .pi / 180
        
        let radius: CGFloat = 80 // Extended radius for external labels
        let centerX: CGFloat = 100
        let centerY: CGFloat = 100
        
        let x = centerX + radius * cos(radians)
        let y = centerY + radius * sin(radians)
        
        // Ensure coordinates are valid
        return CGPoint(
            x: x.isFinite ? x : centerX,
            y: y.isFinite ? y : centerY
        )
    }
}

// External Label Component with connecting line
struct ExternalLabelView: View {
    @Environment(\.appStyle) private var appStyle
    let category: String
    let percentage: Double
    let color: Color
    let position: CGPoint
    
    var body: some View {
        VStack(spacing: 4) {
            // Category icon
            Image(systemName: iconForCategory(category))
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(appStyle.textPrimary)
            
            // Category name
            Text(category)
                .font(.custom("Poppins-Medium", size: 12))
                .foregroundColor(appStyle.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
            
            // Percentage
            Text("\(percentage, specifier: "%.1f")%")
                .font(.custom("Poppins-Bold", size: 11))
                .foregroundColor(appStyle.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(appStyle.surface)
        .cornerRadius(6)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        .position(position)
        .overlay(
            // Connecting line from pie to label
            Path { path in
                let pieRadius: CGFloat = 60
                let centerX: CGFloat = 100
                let centerY: CGFloat = 100
                
                // Calculate angle for this segment - use actual percentage
                guard percentage.isFinite && percentage > 0 else {
                    return // Don't draw line if percentage is invalid
                }
                
                let segmentAngle = (percentage / 100.0) * 360
                let midAngle = segmentAngle / 2
                let radians = midAngle * .pi / 180
                
                let pieX = centerX + pieRadius * cos(radians)
                let pieY = centerY + pieRadius * sin(radians)
                
                // Ensure coordinates are valid
                guard pieX.isFinite && pieY.isFinite && position.x.isFinite && position.y.isFinite else {
                    return
                }
                
                path.move(to: CGPoint(x: pieX, y: pieY))
                path.addLine(to: CGPoint(x: position.x, y: position.y))
            }
            .stroke(color, lineWidth: 1)
        )
    }
    
    // Icon mapping for categories
    private func iconForCategory(_ category: String) -> String {
        switch category.lowercased() {
        case "food", "groceries", "dining":
            return "fork.knife"
        case "transport", "transportation", "drive":
            return "car.fill"
        case "education", "school":
            return "graduationcap.fill"
        case "rent", "housing":
            return "house.fill"
        case "entertainment":
            return "tv.fill"
        case "shopping":
            return "bag.fill"
        case "bills", "utilities":
            return "bolt.fill"
        case "healthcare", "medical":
            return "cross.fill"
        default:
            return "tag.fill"
        }
    }
}

struct MonthlyTrendChart: View {
    @ObservedObject var txVM: TransactionViewModel
    let appStyle: AppTheme
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Stats.monthlyTrend.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                Spacer()
            }
            
            if txVM.monthlyFinancialData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 48))
                        .foregroundColor(appStyle.textTertiary)
                    Text(TranslationKeys.Stats.noTrendData.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textSecondary)
                    Text(TranslationKeys.Stats.addTransactionsMonths.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
            } else {
                Chart(txVM.monthlyFinancialData, id: \.month) { item in
                    LineMark(
                        x: .value("Month", item.month),
                        y: .value("Income", item.income)
                    )
                    .foregroundStyle(appStyle.income)
                    .symbol(Circle().strokeBorder(lineWidth: 2))
                    
                    LineMark(
                        x: .value("Month", item.month),
                        y: .value("Expenses", item.expense)
                    )
                    .foregroundStyle(appStyle.expense)
                    .symbol(Circle().strokeBorder(lineWidth: 2))
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(date, format: .dateTime.month(.abbreviated))
                                    .font(.custom("Poppins-Medium", size: 12))
                                    .foregroundColor(appStyle.textPrimary)
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(appStyle.textPrimary.opacity(0.3))
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let amount = value.as(Double.self) {
                                Text("$\(amount, specifier: "%.0f")")
                                    .font(.custom("Poppins-Medium", size: 12))
                                    .foregroundColor(appStyle.textPrimary)
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(appStyle.textPrimary.opacity(0.3))
                    }
                }
                .chartLegend(position: .bottom, alignment: .center)
                .chartLegend(.visible)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct DailySpendingChart: View {
    @ObservedObject var txVM: TransactionViewModel
    let appStyle: AppTheme
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Stats.dailySpendingPattern.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                Spacer()
            }
            
            if txVM.dailyFinancialData.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "calendar")
                        .font(.system(size: 48))
                        .foregroundColor(appStyle.textTertiary)
                    Text(TranslationKeys.Stats.noDailyData.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textSecondary)
                    Text(TranslationKeys.Stats.addTransactionsDaily.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
            } else {
                Chart(txVM.dailyFinancialData, id: \.date) { item in
                    BarMark(
                        x: .value("Date", item.date),
                        y: .value("Amount", item.balance)
                    )
                    .foregroundStyle(appStyle.accent.gradient)
                    .cornerRadius(4)
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .automatic) { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(date, format: .dateTime.day())
                                    .font(.custom("Poppins-Medium", size: 12))
                                    .foregroundColor(appStyle.textPrimary)
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(appStyle.textPrimary.opacity(0.3))
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let amount = value.as(Double.self) {
                                Text("$\(amount, specifier: "%.0f")")
                                    .font(.custom("Poppins-Medium", size: 12))
                                    .foregroundColor(appStyle.textPrimary)
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(appStyle.textPrimary.opacity(0.3))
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

// MARK: - Stats Transaction Row
struct StatsTransactionRow: View {
    let transaction: Transaction
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var body: some View {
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
    }
}

// MARK: - Category Spending Chart
struct CategorySpendingChart: View {
    @ObservedObject var txVM: TransactionViewModel
    let appStyle: AppTheme
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Top Spending Categories")
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                Spacer()
            }
            
            if txVM.expenseCategories.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 48))
                        .foregroundColor(appStyle.textSecondary)
                    Text("No spending data")
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textSecondary)
                    Text("Add expense transactions to see category breakdown")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 40)
                .frame(maxWidth: .infinity)
            } else {
                let sortedCategories = txVM.expenseCategories.sorted { $0.amount > $1.amount }
                let maxAmount = max(sortedCategories.first?.amount ?? 1, 1) // Ensure never zero
                
                VStack(spacing: 12) {
                    ForEach(Array(sortedCategories.enumerated()), id: \.1.category) { index, item in
                        HStack(spacing: 12) {
                            // Category name
                            Text(item.category)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textPrimary)
                                .frame(width: 80, alignment: .leading)
                            
                            // Bar chart
                            GeometryReader { geometry in
                                let ratio = maxAmount > 0 ? min(item.amount / maxAmount, 1.0) : 0
                                let barWidth = geometry.size.width * ratio
                                
                                ZStack(alignment: .leading) {
                                    // Background bar
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(appStyle.textTertiary.opacity(0.25))
                                        .frame(height: 20)
                                    
                                    // Progress bar - only show if width is valid
                                    if barWidth.isFinite && barWidth > 0 {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(barColor(for: index))
                                            .frame(width: barWidth, height: 20)
                                    }
                                }
                            }
                            .frame(height: 20)
                            
                            // Amount
                            Text(currencyManager.format(amount: item.amount))
                                .font(.custom("Poppins-SemiBold", size: 14))
                                .foregroundColor(appStyle.textPrimary)
                                .frame(width: 60, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
    }
    
    private func barColor(for index: Int) -> Color {
        let colors: [Color] = [
            Color(hex: "#F05047"), // Red
            Color(hex: "#FFA500"), // Orange
            Color(hex: "#FFD700"), // Yellow
            Color(hex: "#FF8C66"), // Light Orange
            Color(hex: "#32CD32"), // Green
            Color(hex: "#1E90FF"), // Blue
            Color(hex: "#9370DB"), // Purple
            Color(hex: "#FF69B4")  // Pink
        ]
        return colors[index % colors.count]
    }
}

#Preview {
    StatsPage()
        .environmentObject(TransactionViewModel())
        .environment(\.appStyle, .light)
}

