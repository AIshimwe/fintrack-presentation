//
//  HomePage.swift
//  FinTrack
//

import SwiftUI

struct HomePage: View {
    @EnvironmentObject var txVM: TransactionViewModel
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var currencyManager: CurrencyManager
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var cachedProfileImage: UIImage? = nil
    
    var body: some View {
        ZStack {
            appStyle.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Banking Header
                BankingHeader(
                    title: TranslationKeys.Dashboard.home.localized,
                    showNotification: true,
                    notificationCount: notificationVM.unreadCount,
                    onNotificationTap: { notificationVM.isPresented = true }
                )
                
                // Main Content
                mainContent

                .focusable(true)
            }
        }
        .accentColor(appStyle.primary)
        .onAppear {
            cachedProfileImage = loadProfileImage(filename: authVM.profile?.profileImageFilename)
        }
        .onChange(of: authVM.profile?.profileImageFilename ?? "") { _ in
            cachedProfileImage = loadProfileImage(filename: authVM.profile?.profileImageFilename)
        }
    }

    private var mainContent: AnyView {
        isDesktopLayout ? AnyView(desktopContent) : AnyView(mobileContent)
    }

    private var mobileContent: some View {
                        ScrollView {
                            AdaptivePageContainer {
                                VStack(spacing: 24) {
                            // User Greeting Card
                            VStack(alignment: .leading, spacing: 16) {
                                HStack(alignment: .center, spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.2))
                                            .frame(width: 56, height: 56)
                                        if let img = cachedProfileImage {
                                            Image(uiImage: img)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 56, height: 56)
                                                .clipShape(Circle())
                                        } else {
                                            Text(userInitials())
                                                .font(.custom("Poppins-Bold", size: 20))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(greetingTitle())
                                            .font(.custom("Poppins-SemiBold", size: 16))
                                            .foregroundColor(.white.opacity(0.8))
                                        Text(authVM.session?.displayName ?? "Welcome")
                                            .font(.custom("Poppins-Bold", size: 24))
                                            .foregroundColor(.white)
                                    }
                                    Spacer()
                                }

                                // Financial Summary Card
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(TranslationKeys.Dashboard.financialSummary.localized)
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundColor(.white.opacity(0.8))

                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(TranslationKeys.Dashboard.totalBalance.localized)
                                                .font(.custom("Poppins-Regular", size: 12))
                                                .foregroundColor(.white.opacity(0.7))
                                            Text(currencyManager.format(amount: txVM.balance))
                                                .font(.custom("Poppins-Bold", size: 24))
                                            .foregroundColor(.white)
                                        }

                                        Spacer()

                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text(TranslationKeys.Dashboard.thisMonth.localized)
                                                .font(.custom("Poppins-Regular", size: 12))
                                                .foregroundColor(.white.opacity(0.7))
                                            Text(txVM.selectedMonth, format: .dateTime.month(.abbreviated).year())
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundColor(.white)
                                        }
                                    }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                            .padding()
                            .background(appStyle.headerBackground)

                            // Content Area
                            VStack(spacing: 0) {
                                // Single primary action: Add Transaction
                                NavigationLink(destination: AddTransactionPage()) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                        Text(TranslationKeys.Transactions.addNew.localized)
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(.white)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(appStyle.primary)
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                            }
                            .background(appStyle.cardBackground)
                            .cornerRadius(20, corners: [.topLeft, .topRight])
                            .offset(y: -10)

                            // MARK: - Date Navigation
                            HStack {
                                Button(action: { changeMonth(by: -1) }) {
                                    Image(systemName: "chevron.left")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.primary)

                                Spacer()

                                Text(monthName(txVM.selectedMonth))
                                    .font(.custom("Poppins-Bold", size: 20))
                                    .foregroundColor(.primary)

                                Spacer()

                                Button(action: { changeMonth(by: 1) }) {
                                    Image(systemName: "chevron.right")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.primary)
                            }
                            .padding(.horizontal)

                        // MARK: - Financial Overview Cards
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            // Balance Card
                            VStack(alignment: .leading, spacing: 8) {
                                Text(TranslationKeys.Dashboard.totalBalance.localized)
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundColor(appStyle.textSecondary)
                                Text(currencyManager.format(amount: txVM.balance))
                                    .font(.custom("Poppins-Bold", size: 20))
                                .foregroundColor(.primary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(appStyle.surface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(appStyle.accent.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)

                            // Monthly Budget Card
                            VStack(alignment: .leading, spacing: 8) {
                                Text(TranslationKeys.Budget.monthlyBudget.localized)
                                    .font(.custom("Poppins-Medium", size: 14))
                                    .foregroundColor(appStyle.textSecondary)
                                Text(currencyManager.format(amount: txVM.monthlyBudget))
                                    .font(.custom("Poppins-Bold", size: 20))
                                .foregroundColor(.primary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(appStyle.surface)
                            )
                            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        }
                        .padding(.horizontal)

                        // MARK: - Income & Expenses Summary
                        VStack(spacing: 16) {
                            HStack {
                                Text(TranslationKeys.Dashboard.financialSummary.localized)
                                    .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(.primary)
                                Spacer()
                            }

                            VStack(spacing: 12) {
                                // Income Row
                                HStack {
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(appStyle.income.opacity(0.1))
                                            .frame(width: 40, height: 40)
                                            .overlay(
                                                Image(systemName: "arrow.down.circle.fill")
                                                    .foregroundColor(appStyle.income)
                                                    .font(.title2)
                                            )

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(TranslationKeys.Transactions.income.localized)
                                                .font(.custom("Poppins-Medium", size: 16))
                                                .foregroundColor(.primary)
                                            Text(TranslationKeys.Dashboard.thisMonth.localized)
                                                .font(.custom("Poppins-Regular", size: 12))
                                                .foregroundColor(appStyle.textSecondary)
                                        }
                                    }

                                    Spacer()

                                    Text(currencyManager.format(amount: txVM.totalIncome))
                                        .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(appStyle.income)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(appStyle.surface)
                                )

                                // Expenses Row
                                HStack {
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(appStyle.expense.opacity(0.1))
                                            .frame(width: 40, height: 40)
                                            .overlay(
                                                Image(systemName: "arrow.up.circle.fill")
                                                    .foregroundColor(appStyle.expense)
                                                    .font(.title2)
                                            )

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(TranslationKeys.Transactions.expense.localized)
                                                .font(.custom("Poppins-Medium", size: 16))
                                                .foregroundColor(.primary)
                                            Text(TranslationKeys.Dashboard.thisMonth.localized)
                                                .font(.custom("Poppins-Regular", size: 12))
                                                .foregroundColor(appStyle.textSecondary)
                                        }
                                    }

                                    Spacer()

                                    Text(currencyManager.format(amount: txVM.totalExpense))
                                        .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(appStyle.expense)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(appStyle.surface)
                                )
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        .padding(.horizontal)

                        // MARK: - Quick Actions
                        VStack(spacing: 16) {
                            HStack {
                                Text(TranslationKeys.Dashboard.quickActions.localized)
                                    .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            .padding(.horizontal)

                            VStack(spacing: 12) {
                                NavigationLink(destination: TransactionsPage()) {
                                    HStack(spacing: 16) {
                                        Image(systemName: "list.bullet")
                                            .font(.title2)
                                            .foregroundColor(appStyle.accent)
                                        Text(TranslationKeys.Dashboard.viewAll.localized + " " + TranslationKeys.Dashboard.transactions.localized)
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(appStyle.textSecondary)
                                    }
                                    .padding()
                                    .background(appStyle.surface)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(PlainButtonStyle())

                            if let csvURL = csvExportURL() {
                                ShareLink(item: csvURL, preview: SharePreview("Transactions CSV")) {
                                        HStack(spacing: 16) {
                                            Image(systemName: "square.and.arrow.up")
                                                .font(.title2)
                                                .foregroundColor(appStyle.accent)
                                            Text(TranslationKeys.Dashboard.exportToCSV.localized)
                                                .font(.custom("Poppins-Medium", size: 16))
                                                .foregroundColor(.primary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption)
                                                .foregroundColor(appStyle.textSecondary)
                                        }
                                        .padding()
                                        .background(appStyle.surface)
                                        .cornerRadius(12)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }

                        // MARK: - Recent Activity
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text(TranslationKeys.Dashboard.recentActivity.localized)
                                    .font(.custom("Poppins-SemiBold", size: 18))
                                    .foregroundColor(.primary)
                                Spacer()
                                NavigationLink(destination: TransactionsPage()) {
                                    Text(TranslationKeys.Dashboard.seeAll.localized)
                                        .font(.custom("Poppins-Medium", size: 14))
                                        .foregroundColor(appStyle.accent)
                                }
                            }
                            .padding(.horizontal)

                            if txVM.filteredTransactions.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "tray")
                                        .font(.system(size: 48))
                                        .foregroundColor(appStyle.textTertiary)
                                    Text(TranslationKeys.Dashboard.noActivityThisMonth.localized)
                                        .font(.custom("Poppins-Medium", size: 16))
                                        .foregroundColor(appStyle.textSecondary)
                                    Text(TranslationKeys.Dashboard.addFirstTransaction.localized)
                                        .font(.custom("Poppins-Regular", size: 14))
                                        .foregroundColor(appStyle.textTertiary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, 40)
                                .frame(maxWidth: .infinity)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(txVM.filteredTransactions.sorted { $0.date > $1.date }.prefix(5)) { transaction in
                                        HStack(spacing: 16) {
                                            Circle()
                                                .fill((transaction.type == .income ? appStyle.income : appStyle.expense).opacity(0.1))
                                                .frame(width: 48, height: 48)
                                                .overlay(
                                                    Image(systemName: transaction.type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                                                        .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
                                                        .font(.title2)
                                                )

                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(transaction.category)
                                                    .font(.custom("Poppins-SemiBold", size: 16))
                                                    .foregroundColor(.primary)
                                                if !transaction.notes.isEmpty {
                                                    Text(transaction.notes)
                                                        .font(.custom("Poppins-Regular", size: 14))
                                                        .foregroundColor(appStyle.textSecondary)
                                                        .lineLimit(1)
                                                }
                                                Text(transaction.date, style: .date)
                                                    .font(.custom("Poppins-Regular", size: 12))
                                                    .foregroundColor(appStyle.textTertiary)
                                            }

                                            Spacer()

                                            VStack(alignment: .trailing, spacing: 4) {
                                                HStack(spacing: 4) {
                                                    Text("$")
                                                        .font(.custom("Poppins-SemiBold", size: 16))
                                                    Text("\(transaction.amount, specifier: "%.2f")")
                                                        .font(.custom("Poppins-SemiBold", size: 16))
                                                }
                                                .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
                                            }
                                        }
                                        .padding()
                                        .background(appStyle.surface)
                                        .cornerRadius(12)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }

                                    Spacer(minLength: 40)
                                }
                            }
                        }

    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(alignment: .top, spacing: 20) {
                VStack(spacing: 20) {
                    summaryPanel
                    quickActionsPanel
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 20) {
                    recentActivityPanel
                    addTransactionPanel
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(20)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }

    private var summaryPanel: some View {
        DesktopPanel(title: TranslationKeys.Dashboard.financialSummary.localized) {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(appStyle.accent.opacity(0.15))
                                .frame(width: 56, height: 56)
                            Text(userInitials())
                                .font(.custom("Poppins-Bold", size: 20))
                                .foregroundColor(appStyle.accent)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(greetingTitle())
                                .font(.custom("Poppins-SemiBold", size: 16))
                                .foregroundColor(appStyle.textSecondary)
                            Text(authVM.session?.displayName ?? "Welcome")
                                .font(.custom("Poppins-Bold", size: 24))
                                .foregroundColor(appStyle.textPrimary)
                        }
                        Spacer()
                    }

                    HStack {
                        Button(action: { changeMonth(by: -1) }) {
                            Image(systemName: "chevron.left")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(appStyle.textPrimary)

                        Spacer()

                        Text(monthName(txVM.selectedMonth))
                            .font(.custom("Poppins-Bold", size: 18))
                            .foregroundColor(appStyle.textPrimary)

                        Spacer()

                        Button(action: { changeMonth(by: 1) }) {
                            Image(systemName: "chevron.right")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(appStyle.textPrimary)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(TranslationKeys.Dashboard.totalBalance.localized)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                            Text(currencyManager.format(amount: txVM.balance))
                                .font(.custom("Poppins-Bold", size: 20))
                                .foregroundColor(appStyle.textPrimary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(appStyle.surface)
                        .cornerRadius(12)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(TranslationKeys.Budget.monthlyBudget.localized)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                            Text(currencyManager.format(amount: txVM.monthlyBudget))
                                .font(.custom("Poppins-Bold", size: 20))
                                .foregroundColor(appStyle.textPrimary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(appStyle.surface)
                        .cornerRadius(12)
                    }

                    VStack(spacing: 10) {
                        HStack {
                            Text(TranslationKeys.Transactions.income.localized)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                            Spacer()
                            Text(currencyManager.format(amount: txVM.totalIncome))
                                .font(.custom("Poppins-SemiBold", size: 16))
                                .foregroundColor(appStyle.income)
                        }
                        HStack {
                            Text(TranslationKeys.Transactions.expense.localized)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                            Spacer()
                            Text(currencyManager.format(amount: txVM.totalExpense))
                                .font(.custom("Poppins-SemiBold", size: 16))
                                .foregroundColor(appStyle.expense)
                        }
                    }
                }
                .padding(.bottom, 4)
            }
        }
    }

    private var quickActionsPanel: some View {
        DesktopPanel(title: TranslationKeys.Dashboard.quickActions.localized) {
            ScrollView {
                VStack(spacing: 12) {
                    NavigationLink(destination: TransactionsPage()) {
                        HStack(spacing: 12) {
                            Image(systemName: "list.bullet")
                                .font(.title3)
                                .foregroundColor(appStyle.accent)
                            Text(TranslationKeys.Dashboard.viewAll.localized + " " + TranslationKeys.Dashboard.transactions.localized)
                                .font(.custom("Poppins-Medium", size: 15))
                                .foregroundColor(appStyle.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(appStyle.textSecondary)
                        }
                        .padding()
                        .background(appStyle.surface)
                        .cornerRadius(12)
                    }
                    .buttonStyle(PlainButtonStyle())

                    if let csvURL = csvExportURL() {
                        ShareLink(item: csvURL, preview: SharePreview("Transactions CSV")) {
                            HStack(spacing: 12) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.title3)
                                    .foregroundColor(appStyle.accent)
                                Text(TranslationKeys.Dashboard.exportToCSV.localized)
                                    .font(.custom("Poppins-Medium", size: 15))
                                    .foregroundColor(appStyle.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(appStyle.textSecondary)
                            }
                            .padding()
                            .background(appStyle.surface)
                            .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }

    private var recentActivityPanel: some View {
        DesktopPanel(title: TranslationKeys.Dashboard.recentActivity.localized) {
            ScrollView {
                VStack(spacing: 12) {
                    if txVM.filteredTransactions.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "tray")
                                .font(.system(size: 40))
                                .foregroundColor(appStyle.textTertiary)
                            Text(TranslationKeys.Dashboard.noActivityThisMonth.localized)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                        }
                        .padding(.vertical, 20)
                    } else {
                        ForEach(txVM.filteredTransactions.sorted { $0.date > $1.date }.prefix(10)) { transaction in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill((transaction.type == .income ? appStyle.income : appStyle.expense).opacity(0.1))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Image(systemName: transaction.type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                                            .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
                                            .font(.title3)
                                    )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(transaction.category)
                                        .font(.custom("Poppins-SemiBold", size: 15))
                                        .foregroundColor(appStyle.textPrimary)
                                    if !transaction.notes.isEmpty {
                                        Text(transaction.notes)
                                            .font(.custom("Poppins-Regular", size: 13))
                                            .foregroundColor(appStyle.textSecondary)
                                            .lineLimit(1)
                                    }
                                }
                                Spacer()
                                Text(currencyManager.format(amount: transaction.amount))
                                    .font(.custom("Poppins-SemiBold", size: 14))
                                    .foregroundColor(transaction.type == .income ? appStyle.income : appStyle.expense)
                            }
                            .padding(12)
                            .background(appStyle.surface)
                            .cornerRadius(12)
                        }
                    }
                }
            }
        }
    }

    private var addTransactionPanel: some View {
        DesktopPanel(title: TranslationKeys.Transactions.addNew.localized) {
            NavigationLink(destination: AddTransactionPage()) {
                HStack(spacing: 12) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                    Text(TranslationKeys.Transactions.addNew.localized)
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding()
                .background(appStyle.primary)
                .cornerRadius(12)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // Functions to navigate through months
    private func changeMonth(by months: Int) {
        if let newDate = Calendar.current.date(byAdding: .month, value: months, to: txVM.selectedMonth) {
            withAnimation(.easeInOut(duration: 0.25)) {
                txVM.selectedMonth = newDate
            }
        }
    }
    
    // MARK: - Helpers
    private func greetingTitle() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return TranslationKeys.Greetings.goodMorning.localized
        case 12..<17: return TranslationKeys.Greetings.goodAfternoon.localized
        case 17..<22: return TranslationKeys.Greetings.goodEvening.localized
        default: return TranslationKeys.Greetings.welcomeBack.localized
        }
    }
    
    private func userInitials() -> String {
        let name = (authVM.session?.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "FT" }
        let parts = name.split(separator: " ")
        let initials = parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined()
        return initials.isEmpty ? "FT" : initials
    }

    private func loadProfileImage(filename: String?) -> UIImage? {
        guard let filename, !filename.isEmpty else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }
    
    private func csvExportURL() -> URL? {
        let source = txVM.transactions
        guard !source.isEmpty else { return nil }
        let csv = csvString(from: source)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let filename = "fintrack-transactions-\(formatter.string(from: Date())).csv"

        let fileManager = FileManager.default
        guard let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let exportDir = documents.appendingPathComponent("FinTrack/Exports", isDirectory: true)
        try? fileManager.createDirectory(at: exportDir, withIntermediateDirectories: true)
        let fileURL = exportDir.appendingPathComponent(filename)

        do {
            try csv.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            return nil
        }
    }

    private func csvString(from transactions: [Transaction]) -> String {
        let header = "id,type,amount,category,date,notes\n"
        let rows = transactions.map { tx in
            let id = tx.id.uuidString
            let type = tx.type.rawValue
            let amount = String(format: "%.2f", tx.amount)
            let category = tx.category.replacingOccurrences(of: ",", with: " ")
            let iso = ISO8601DateFormatter().string(from: tx.date)
            let notes = tx.notes.replacingOccurrences(of: ",", with: " ")
            return "\(id),\(type),\(amount),\(category),\(iso),\(notes)"
        }.joined(separator: "\n")
        return header + rows
    }
    
    private func monthName(_ date: Date) -> String {
        let month = Calendar.current.component(.month, from: date)
        let year = Calendar.current.component(.year, from: date)
        
        let monthKey: String
        switch month {
        case 1: monthKey = TranslationKeys.Calendar.january.localized
        case 2: monthKey = TranslationKeys.Calendar.february.localized
        case 3: monthKey = TranslationKeys.Calendar.march.localized
        case 4: monthKey = TranslationKeys.Calendar.april.localized
        case 5: monthKey = TranslationKeys.Calendar.may.localized
        case 6: monthKey = TranslationKeys.Calendar.june.localized
        case 7: monthKey = TranslationKeys.Calendar.july.localized
        case 8: monthKey = TranslationKeys.Calendar.august.localized
        case 9: monthKey = TranslationKeys.Calendar.september.localized
        case 10: monthKey = TranslationKeys.Calendar.october.localized
        case 11: monthKey = TranslationKeys.Calendar.november.localized
        case 12: monthKey = TranslationKeys.Calendar.december.localized
        default: monthKey = ""
        }
        
        return "\(monthKey) \(year)"
    }
}

struct HomePage_Previews: PreviewProvider {
    static var previews: some View {
        HomePage()
            .environmentObject(TransactionViewModel())
            .environmentObject(AuthViewModel())
            .environment(\.appStyle, .light)
    }
}
