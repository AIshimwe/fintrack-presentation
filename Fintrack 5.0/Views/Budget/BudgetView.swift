////
////  BudgetView.swift
////  FinTrack
////
////  Created by Agasaro Auca on 30/07/2025.
////
//
//import SwiftUI
//
//struct BudgetView: View {
//    @EnvironmentObject var transactionVM: TransactionViewModel
//    @State private var selectedCategory = "Rent"
//    @State private var budgetAmount: String = ""
//
//    var body: some View {
//        NavigationView {
//            Form {
//                Picker("Select Category", selection: $selectedCategory) {
//                    ForEach(transactionVM.categories, id: \.self) { category in
//                        Text(category)
//                    }
//                }
//
//                TextField("Set Budget Amount", text: $budgetAmount)
//                    .keyboardType(.decimalPad)
//
//                Button("Set Budget") {
//                    if let amount = Double(budgetAmount) {
//                        transactionVM.setBudget(for: selectedCategory, amount: amount)
//                        budgetAmount = ""
//                    }
//                }
//
//                Section(header: Text("Budgets Summary")) {
//                    ForEach(transactionVM.categories, id: \.self) { category in
//                        if let budget = transactionVM.budgets[category] {
//                            let remaining = transactionVM.budgetRemaining(for: category)
//                            let ratio = transactionVM.spendingRatio(for: category)
//
//                            VStack(alignment: .leading, spacing: 4) {
//                                Text("\(category): Used $\(String(format: "%.2f", budget - remaining)) of $\(String(format: "%.2f", budget))")
//
//                                ProgressView(value: ratio)
//                                    .progressViewStyle(LinearProgressViewStyle(tint: ratio >= 1 ? .red : .blue))
//                            }
//                        }
//                    }
//                }
//            }
//            .navigationTitle("Budget Manager")
//        }
//    }
//}
//
//#Preview {
//    BudgetView().environmentObject(TransactionViewModel())
//}


//
//  BudgetView.swift
//  FinTrack
//
//  Created by Agasaro Auca on 30/07/2025.
//

import SwiftUI

struct BudgetView: View {
    @EnvironmentObject var transactionVM: TransactionViewModel
    @State private var selectedCategory = "Rent"
    @State private var budgetAmount: String = ""
    private var canEdit: Bool {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        return role.isEmpty || role == "admin"
    }

    var body: some View {
        NavigationView {
            Form {
                Picker("Select Category", selection: $selectedCategory) {
                    ForEach(transactionVM.categories, id: \.self) { category in
                        Text(category)
                    }
                }

                TextField("Set Budget Amount", text: $budgetAmount)
                    .keyboardType(.decimalPad)

                Button("Set Budget") {
                    if let amount = Double(budgetAmount) {
                        _ = transactionVM.setBudget(for: selectedCategory, amount: amount)
                        budgetAmount = ""
                    }
                }
                .disabled(!canEdit)

                Section(header: Text("Budgets Summary")) {
                    ForEach(transactionVM.budgets.sorted(by: { $0.key < $1.key }), id: \.key) { category, budget in
                        let remaining = transactionVM.budgetRemaining(for: category)
                        let ratio = transactionVM.spendingRatio(for: category)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(category): Used $\(String(format: "%.2f", budget - remaining)) of $\(String(format: "%.2f", budget))")
                            ProgressView(value: ratio)
                                .progressViewStyle(LinearProgressViewStyle(tint: ratio >= 1 ? .red : .blue))
                        }
                    }
                }
            }
            .navigationTitle("Budget Manager")
        }
    }
}

#Preview {
    BudgetView().environmentObject(TransactionViewModel())
}
