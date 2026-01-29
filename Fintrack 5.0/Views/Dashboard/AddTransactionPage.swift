//
//  AddTransactionPage.swift
//  FinTrack
//
//  Created by Agasaro Auca on 10/07/2025.
//

import SwiftUI

struct AddTransactionPage: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @State private var type: TransactionType = .expense
    @State private var amount = ""
    @State private var category = ""
    @State private var date = Date()
    @State private var notes = ""
    @State private var showNotice = false
    @State private var noticeMessage = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                if isDesktopLayout {
                    desktopContent
                } else {
                    ScrollView {
                        AdaptivePageContainer {
                            VStack(spacing: 24) {
                                TransactionTypeSelector(type: $type, appStyle: appStyle, allowIncome: canUseIncome)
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
                }
            }
            .navigationTitle("Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        .onAppear {
            // Preselect a default category so the Save button isn't disabled by default
            if category.isEmpty { category = (type.categories.first ?? "") }
        }
        .onChange(of: type) {
            // When switching type, reset to a sensible default category
            category = (type.categories.first ?? "")
        }
        .onChange(of: txVM.transactionNotice) {
            if let notice = txVM.transactionNotice {
                noticeMessage = notice
                showNotice = true
                txVM.transactionNotice = nil
            }
        }
        .alert("Notice", isPresented: $showNotice) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(noticeMessage)
        }
    }
    
    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            let totalWidth = proxy.size.width
            let leftWidth = max(420, totalWidth * 0.58)
            let rightWidth = max(360, totalWidth * 0.36)

            HStack(alignment: .top, spacing: 16) {
                DesktopPanel(title: TranslationKeys.Transactions.addNew.localized) {
                    ScrollView {
                        VStack(spacing: 16) {
                            TransactionTypeSelector(type: $type, appStyle: appStyle, allowIncome: canUseIncome)
                            AmountField(amount: $amount, appStyle: appStyle)
                            CategoryField(category: $category, type: type, appStyle: appStyle)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(width: leftWidth, height: proxy.size.height, alignment: .top)

                DesktopPanel(title: "Details & Save") {
                    ScrollView {
                        VStack(spacing: 16) {
                            DateField(date: $date, appStyle: appStyle)
                            NotesField(notes: $notes, appStyle: appStyle)
                            SaveButton(canSave: canSave, appStyle: appStyle, action: saveTransaction)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(width: rightWidth, height: proxy.size.height, alignment: .top)

                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }

    private var canSave: Bool {
        amountDouble != nil && !category.isEmpty
    }
    
    private func saveTransaction() {
        guard let doubleAmount = amountDouble else { return }
        if type == .income && !canUseIncome {
            noticeMessage = "Members can only record expenses."
            showNotice = true
            return
        }
        
        var newTransaction = Transaction(
            id: UUID(),
            type: type,
            amount: doubleAmount,
            category: category,
            date: date,
            notes: notes
        )
        let ownerEmail: String? = {
            if let email = authVM.session?.email, !email.isEmpty { return email }
            if let email = authVM.profile?.email, !email.isEmpty { return email }
            let pending = authVM.pendingEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            return pending.isEmpty ? nil : pending
        }()
        if let ownerEmail {
            newTransaction.ownerEmail = ownerEmail
        }
        
        txVM.addTransaction(newTransaction)
        dismiss()
    }

    private var canUseIncome: Bool {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        return role.isEmpty || role == "admin"
    }

    private var amountDouble: Double? {
        // Locale-aware parsing with fallback for common separators
        let formatter = NumberFormatter()
        formatter.locale = .current
        formatter.numberStyle = .decimal
        if let number = formatter.number(from: amount.trimmingCharacters(in: .whitespacesAndNewlines)) {
            return number.doubleValue
        }
        // Fallback tries swapping comma and dot
        let swapped = amount.replacingOccurrences(of: ",", with: ".")
        if let number = Double(swapped) { return number }
        return nil
    }
}

// MARK: - View Components
// Note: Transaction form components are now defined in TransactionFormComponents.swift

#Preview {
    AddTransactionPage()
        .environmentObject(TransactionViewModel())
        .environment(\.appStyle, .light)
}
