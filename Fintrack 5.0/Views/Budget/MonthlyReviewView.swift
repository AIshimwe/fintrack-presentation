//import SwiftUI
//
//struct MonthlyReviewView: View {
//    @EnvironmentObject var transactionVM: TransactionViewModel
//    @State private var selectedMonth = Calendar.current.component(.month, from: Date())
//    @State private var selectedYear = Calendar.current.component(.year, from: Date())
//
//    var months: [String] {
//        DateFormatter().monthSymbols
//    }
//
//    var monthlyReport: (income: Double, expenses: Double, net: Double) {
//        transactionVM.monthlyReview(for: selectedMonth, year: selectedYear)
//    }
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 20) {
//                Picker("Select Month", selection: $selectedMonth) {
//                    ForEach(1...12, id: \.self) { month in
//                        Text(months[month - 1]).tag(month)
//                    }
//                }
//                .pickerStyle(WheelPickerStyle())
//
//                Picker("Select Year", selection: $selectedYear) {
//                    ForEach((2020...2030), id: \.self) { year in
//                        Text("\(year)").tag(year)
//                    }
//                }
//                .pickerStyle(WheelPickerStyle())
//
//                VStack(alignment: .leading, spacing: 8) {
//                    Text("Income: $\(String(format: "%.2f", monthlyReport.income))")
//                    Text("Expenses: $\(String(format: "%.2f", monthlyReport.expenses))")
//                    Text("Net Savings: $\(String(format: "%.2f", monthlyReport.net))")
//                        .foregroundColor(monthlyReport.net >= 0 ? .green : .red)
//                }
//                .font(.headline)
//                .padding()
//
//                Spacer()
//            }
//            .padding()
//            .navigationTitle("Monthly Review")
//        }
//    }
//}
//
//  MonthlyReviewView.swift
//  FinTrack
//
//  Created by Agasaro Auca on 30/07/2025.
//

//
//  MonthlyReviewView.swift
//  FinTrack
//
//  Created by Agasaro Auca on 30/07/2025.
//

import SwiftUI
import Charts

struct MonthlyReviewView: View {
    @EnvironmentObject var transactionVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    let selectedMonth: Date

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(selectedMonth, format: .dateTime.month(.wide).year())
                    .font(.title)
                    .bold()
                    .foregroundColor(appStyle.textPrimary)
                
                Text("Here is your detailed financial breakdown for the selected month.")
                    .foregroundColor(.secondary)
                
                // MARK: - Balance Trend Chart
                VStack(alignment: .leading) {
                    Text("Balance Trend")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    Chart {
                        ForEach(transactionVM.dailyFinancialData(for: selectedMonth), id: \.date) { data in
                            LineMark(
                                x: .value("Day", data.date),
                                y: .value("Balance", data.balance)
                            )
                            .symbol(.circle)
                            .foregroundStyle(appStyle.accent)
                        }
                    }
                    .frame(height: 250)
                    .padding()
                    .background(appStyle.background)
                    .cornerRadius(12)
                }
                
                // MARK: - Income vs Expense Chart
                VStack(alignment: .leading) {
                    Text("Income vs. Expenses")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    Chart {
                        ForEach(transactionVM.monthlyFinancialData, id: \.month) { data in
                            BarMark(
                                x: .value("Month", data.month, unit: .month),
                                y: .value("Income", data.income)
                            )
                            .foregroundStyle(appStyle.income)
                            
                            BarMark(
                                x: .value("Month", data.month, unit: .month),
                                y: .value("Expense", data.expense)
                            )
                            .foregroundStyle(appStyle.expense)
                        }
                    }
                    .frame(height: 250)
                    .padding()
                    .background(appStyle.background)
                    .cornerRadius(12)
                }

                // MARK: - Budget vs Actual Spending
                VStack(alignment: .leading) {
                    Text("Budget vs. Actual Spending")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(transactionVM.budgets.sorted(by: { $0.key < $1.key }), id: \.key) { category, budget in
                        let used = budget - transactionVM.budgetRemaining(for: category)
                        let ratio = transactionVM.spendingRatio(for: category)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("\(category) Budget:")
                                Spacer()
                                Text("$\(used, specifier: "%.2f") / $\(budget, specifier: "%.2f")")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(appStyle.textPrimary)
                            
                            ProgressView(value: ratio)
                                .progressViewStyle(LinearProgressViewStyle(tint: ratio >= 1 ? appStyle.expense : appStyle.income))
                        }
                        .padding(.vertical, 8)
                    }
                }
                .padding()
                .background(appStyle.background)
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("Monthly Review")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct MonthlyReviewView_Previews: PreviewProvider {
    static var previews: some View {
        MonthlyReviewView(selectedMonth: Date())
            .environmentObject(TransactionViewModel())
            .environment(\.appStyle, .light)
    }
}
