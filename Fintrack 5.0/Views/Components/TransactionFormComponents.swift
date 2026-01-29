//
//  TransactionFormComponents.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import SwiftUI

// MARK: - Transaction Form Components

struct TransactionTypeSelector: View {
    @Binding var type: TransactionType
    let appStyle: AppTheme
    let allowIncome: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Transaction Type")
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                Button(action: { type = .expense }) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                        Text("Expense")
                            .font(.custom("Poppins-Medium", size: 16))
                    }
                    .foregroundColor(type == .expense ? .white : appStyle.expense)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(type == .expense ? appStyle.expense : appStyle.expense.opacity(0.1))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(type == .expense ? appStyle.expense : appStyle.expense.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: { type = .income }) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.title2)
                        Text("Income")
                            .font(.custom("Poppins-Medium", size: 16))
                    }
                    .foregroundColor(type == .income ? .white : appStyle.income)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(type == .income ? appStyle.income : appStyle.income.opacity(0.1))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(type == .income ? appStyle.income : appStyle.income.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(!allowIncome)
                .opacity(allowIncome ? 1.0 : 0.5)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

extension TransactionTypeSelector {
    init(type: Binding<TransactionType>, appStyle: AppTheme) {
        self._type = type
        self.appStyle = appStyle
        self.allowIncome = true
    }
}

struct AmountField: View {
    @Binding var amount: String
    let appStyle: AppTheme
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Amount")
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 8) {
                Text(currencySymbol)
                    .font(.custom("Poppins-Bold", size: 24))
                    .foregroundColor(.primary)
                
                TextField("0.00", text: $amount)
                    .font(.custom("Poppins-Bold", size: 24))
                    .foregroundColor(.primary)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.leading)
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
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var currencySymbol: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyManager.currencyCode
        return formatter.currencySymbol ?? "$"
    }
}

struct CategoryField: View {
    @Binding var category: String
    let type: TransactionType
    let appStyle: AppTheme
    
    private var categories: [String] {
        type.categories
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Category")
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Picker("Category", selection: $category) {
                Text("Select Category").tag("")
                ForEach(categories, id: \.self) { cat in
                    Text(cat).tag(cat)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(appStyle.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(appStyle.textTertiary.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct DateField: View {
    @Binding var date: Date
    let appStyle: AppTheme
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Date")
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            DatePicker("", selection: $date, displayedComponents: .date)
                .datePickerStyle(.compact)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(appStyle.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(appStyle.textTertiary.opacity(0.3), lineWidth: 1)
                        )
                )
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct NotesField: View {
    @Binding var notes: String
    let appStyle: AppTheme
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Notes (Optional)")
                .font(.custom("Poppins-SemiBold", size: 18))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("Add a note...", text: $notes, axis: .vertical)
                .font(.custom("Poppins-Regular", size: 16))
                .foregroundColor(.primary)
                .lineLimit(3...6)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(appStyle.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(appStyle.textTertiary.opacity(0.3), lineWidth: 1)
                        )
                )
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}

struct SaveButton: View {
    let canSave: Bool
    let appStyle: AppTheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("Save Transaction")
                    .font(.custom("Poppins-SemiBold", size: 18))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(canSave ? appStyle.accent : appStyle.textTertiary)
            )
            .shadow(color: canSave ? appStyle.accent.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
        }
        .disabled(!canSave)
        .padding(.horizontal)
    }
}


