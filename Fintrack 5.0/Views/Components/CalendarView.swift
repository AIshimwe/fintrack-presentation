//
//  CalendarView.swift
//  FinTrack
//
//  A fully functional calendar view with transaction highlights and day detail view
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var transactionVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @Environment(\.calendar) var calendar
    
    @State private var selectedDate: Date?
    @State private var currentMonth: Date = Date()
    @State private var showDayDetail = false
    
    // Get all months with transactions for navigation
    private var monthsWithData: [Date] {
        let calendar = Calendar.current
        let uniqueMonths = Set(transactionVM.transactions.map { tx in
            calendar.date(from: calendar.dateComponents([.year, .month], from: tx.date))!
        })
        return Array(uniqueMonths).sorted()
    }
    
    private var monthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
    
    private var daysInMonth: [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
              let monthLastWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.end - 1)
        else {
            return []
        }
        
        var dates: [Date] = []
        var date = monthFirstWeek.start
        
        while date < monthLastWeek.end {
            dates.append(date)
            date = calendar.date(byAdding: .day, value: 1, to: date)!
        }
        
        return dates
    }
    
    // Get transactions for a specific date
    private func transactionsForDate(_ date: Date) -> [Transaction] {
        transactionVM.transactions.filter { tx in
            calendar.isDate(tx.date, inSameDayAs: date)
        }
    }
    
    // Check if date has transactions
    private func hasTransactions(_ date: Date) -> Bool {
        !transactionsForDate(date).isEmpty
    }
    
    // Get total amount for date (income - expenses)
    private func totalForDate(_ date: Date) -> Double {
        let txs = transactionsForDate(date)
        let income = txs.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        let expense = txs.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
        return income - expense
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Month navigation
            HStack {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.left")
                        .font(.title3)
                        .foregroundColor(appStyle.accent)
                        .padding()
                }
                .accessibilityLabel("Previous month")
                
                Spacer()
                
                Text(monthFormatter.string(from: currentMonth))
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(appStyle.textPrimary)
                
                Spacer()
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.right")
                        .font(.title3)
                        .foregroundColor(appStyle.accent)
                        .padding()
                }
                .accessibilityLabel("Next month")
            }
            .padding(.horizontal)
            
            // Weekday headers
            HStack(spacing: 0) {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { weekday in
                    Text(weekday)
                        .font(.custom("Poppins-SemiBold", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(daysInMonth, id: \.self) { date in
                    CalendarDayCell(
                        date: date,
                        isInCurrentMonth: calendar.isDate(date, equalTo: currentMonth, toGranularity: .month),
                        isSelected: selectedDate != nil && calendar.isDate(date, inSameDayAs: selectedDate!),
                        isToday: calendar.isDateInToday(date),
                        hasTransactions: hasTransactions(date),
                        total: totalForDate(date),
                        onTap: {
                            selectDate(date)
                        }
                    )
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .sheet(isPresented: $showDayDetail) {
            if let date = selectedDate {
                DayDetailView(date: date, transactions: transactionsForDate(date))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Calendar for \(monthFormatter.string(from: currentMonth))")
    }
    
    private func previousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            withAnimation {
                currentMonth = newMonth
                selectedDate = nil
            }
        }
    }
    
    private func nextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            withAnimation {
                currentMonth = newMonth
                selectedDate = nil
            }
        }
    }
    
    private func selectDate(_ date: Date) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        selectedDate = date
        if hasTransactions(date) {
            showDayDetail = true
        }
    }
}

struct CalendarDayCell: View {
    @Environment(\.appStyle) var appStyle
    
    let date: Date
    let isInCurrentMonth: Bool
    let isSelected: Bool
    let isToday: Bool
    let hasTransactions: Bool
    let total: Double
    let onTap: () -> Void
    
    private var dayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(dayFormatter.string(from: date))
                    .font(.custom("Poppins-Medium", size: 14))
                    .foregroundColor(textColor)
                
                // Transaction indicator
                if hasTransactions {
                    Circle()
                        .fill(indicatorColor)
                        .frame(width: 4, height: 4)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: isSelected ? 2 : 0)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .opacity(isInCurrentMonth ? 1.0 : 0.3)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(hasTransactions ? "Has transactions. Double tap to view details" : "No transactions")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
    
    private var textColor: Color {
        if isSelected {
            return .white
        } else if isToday {
            return appStyle.accent
        } else {
            return appStyle.textPrimary
        }
    }
    
    private var backgroundColor: Color {
        if isSelected {
            return appStyle.accent
        } else if isToday {
            return appStyle.accent.opacity(0.1)
        } else {
            return appStyle.surface
        }
    }
    
    private var borderColor: Color {
        isToday ? appStyle.accent : Color.clear
    }
    
    private var indicatorColor: Color {
        if isSelected {
            return .white
        } else if total > 0 {
            return appStyle.income
        } else if total < 0 {
            return appStyle.expense
        } else {
            return appStyle.textTertiary
        }
    }
    
    private var accessibilityLabel: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        var label = formatter.string(from: date)
        
        if isToday {
            label += ", Today"
        }
        
        if hasTransactions {
            if total > 0 {
                label += ", Net positive"
            } else if total < 0 {
                label += ", Net negative"
            } else {
                label += ", Net zero"
            }
        }
        
        return label
    }
}

struct DayDetailView: View {
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var currencyManager: CurrencyManager
    
    let date: Date
    let transactions: [Transaction]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter
    }
    
    private var totalIncome: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpense: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Summary card
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Income")
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundColor(appStyle.textSecondary)
                                    Text(currencyManager.format(amount: totalIncome))
                                        .font(.custom("Poppins-Bold", size: 20))
                                        .foregroundColor(appStyle.income)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Expenses")
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundColor(appStyle.textSecondary)
                                    Text(currencyManager.format(amount: totalExpense))
                                        .font(.custom("Poppins-Bold", size: 20))
                                        .foregroundColor(appStyle.expense)
                                }
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("Net")
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundColor(appStyle.textSecondary)
                                
                                Spacer()
                                
                                Text(currencyManager.format(amount: totalIncome - totalExpense))
                                    .font(.custom("Poppins-Bold", size: 22))
                                    .foregroundColor(totalIncome - totalExpense >= 0 ? appStyle.income : appStyle.expense)
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(16)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        .padding(.horizontal)
                        
                        // Transactions list
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Transactions")
                                .font(.custom("Poppins-SemiBold", size: 18))
                                .foregroundColor(appStyle.textPrimary)
                                .padding(.horizontal)
                            
                            ForEach(transactions.sorted { $0.date > $1.date }) { transaction in
                                TransactionRowView(transaction: transaction)
                                    .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle(dateFormatter.string(from: date))
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(appStyle.accent)
                    .font(.custom("Poppins-SemiBold", size: 16))
                }
            }
        }
    }
}

struct TransactionRowView: View {
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    
    let transaction: Transaction
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: transaction.type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                .font(.title2)
                .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category)
                    .font(.custom("Poppins-SemiBold", size: 16))
                    .foregroundColor(appStyle.textPrimary)
                
                HStack(spacing: 8) {
                    Text(timeFormatter.string(from: transaction.date))
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                    
                    if !transaction.notes.isEmpty {
                        Text("•")
                            .foregroundColor(appStyle.textTertiary)
                        Text(transaction.notes)
                            .font(.custom("Poppins-Regular", size: 12))
                            .foregroundColor(appStyle.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer()
            
            // Amount
            Text(currencyManager.format(amount: transaction.amount))
                .font(.custom("Poppins-Bold", size: 18))
                .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
        }
        .padding()
        .background(appStyle.surface)
        .cornerRadius(12)
    }
}

#Preview {
    CalendarView()
        .environmentObject(TransactionViewModel())
        .environmentObject(CurrencyManager.shared)
        .environment(\.appStyle, .light)
}
















