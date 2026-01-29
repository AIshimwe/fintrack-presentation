//
//  CurrencyPickerView.swift
//  FinTrack
//
//  Searchable currency picker with ISO 4217 codes
//

import SwiftUI

struct Currency: Identifiable, Equatable {
    let id = UUID()
    let code: String
    let name: String
    let symbol: String
    let flag: String
    
    var displayName: String {
        "\(flag) \(code) - \(name) (\(symbol))"
    }
}

// ISO 4217 Currency List
let currencies: [Currency] = [
    Currency(code: "USD", name: "US Dollar", symbol: "$", flag: "🇺🇸"),
    Currency(code: "EUR", name: "Euro", symbol: "€", flag: "🇪🇺"),
    Currency(code: "GBP", name: "British Pound", symbol: "£", flag: "🇬🇧"),
    Currency(code: "JPY", name: "Japanese Yen", symbol: "¥", flag: "🇯🇵"),
    Currency(code: "CNY", name: "Chinese Yuan", symbol: "¥", flag: "🇨🇳"),
    Currency(code: "AUD", name: "Australian Dollar", symbol: "$", flag: "🇦🇺"),
    Currency(code: "CAD", name: "Canadian Dollar", symbol: "$", flag: "🇨🇦"),
    Currency(code: "CHF", name: "Swiss Franc", symbol: "Fr", flag: "🇨🇭"),
    Currency(code: "SEK", name: "Swedish Krona", symbol: "kr", flag: "🇸🇪"),
    Currency(code: "NZD", name: "New Zealand Dollar", symbol: "$", flag: "🇳🇿"),
    Currency(code: "INR", name: "Indian Rupee", symbol: "₹", flag: "🇮🇳"),
    Currency(code: "KRW", name: "South Korean Won", symbol: "₩", flag: "🇰🇷"),
    Currency(code: "SGD", name: "Singapore Dollar", symbol: "$", flag: "🇸🇬"),
    Currency(code: "HKD", name: "Hong Kong Dollar", symbol: "$", flag: "🇭🇰"),
    Currency(code: "NOK", name: "Norwegian Krone", symbol: "kr", flag: "🇳🇴"),
    Currency(code: "MXN", name: "Mexican Peso", symbol: "$", flag: "🇲🇽"),
    Currency(code: "ZAR", name: "South African Rand", symbol: "R", flag: "🇿🇦"),
    Currency(code: "BRL", name: "Brazilian Real", symbol: "R$", flag: "🇧🇷"),
    Currency(code: "RUB", name: "Russian Ruble", symbol: "₽", flag: "🇷🇺"),
    Currency(code: "TRY", name: "Turkish Lira", symbol: "₺", flag: "🇹🇷"),
    Currency(code: "PLN", name: "Polish Zloty", symbol: "zł", flag: "🇵🇱"),
    Currency(code: "THB", name: "Thai Baht", symbol: "฿", flag: "🇹🇭"),
    Currency(code: "IDR", name: "Indonesian Rupiah", symbol: "Rp", flag: "🇮🇩"),
    Currency(code: "HUF", name: "Hungarian Forint", symbol: "Ft", flag: "🇭🇺"),
    Currency(code: "CZK", name: "Czech Koruna", symbol: "Kč", flag: "🇨🇿"),
    Currency(code: "ILS", name: "Israeli Shekel", symbol: "₪", flag: "🇮🇱"),
    Currency(code: "CLP", name: "Chilean Peso", symbol: "$", flag: "🇨🇱"),
    Currency(code: "PHP", name: "Philippine Peso", symbol: "₱", flag: "🇵🇭"),
    Currency(code: "AED", name: "UAE Dirham", symbol: "د.إ", flag: "🇦🇪"),
    Currency(code: "SAR", name: "Saudi Riyal", symbol: "﷼", flag: "🇸🇦"),
    Currency(code: "RWF", name: "Rwandan Franc", symbol: "FRw", flag: "🇷🇼"),
    Currency(code: "MYR", name: "Malaysian Ringgit", symbol: "RM", flag: "🇲🇾"),
    Currency(code: "DKK", name: "Danish Krone", symbol: "kr", flag: "🇩🇰"),
    Currency(code: "RON", name: "Romanian Leu", symbol: "lei", flag: "🇷🇴"),
    Currency(code: "ARS", name: "Argentine Peso", symbol: "$", flag: "🇦🇷"),
    Currency(code: "VND", name: "Vietnamese Dong", symbol: "₫", flag: "🇻🇳"),
    Currency(code: "EGP", name: "Egyptian Pound", symbol: "£", flag: "🇪🇬"),
    Currency(code: "PKR", name: "Pakistani Rupee", symbol: "₨", flag: "🇵🇰"),
    Currency(code: "NGN", name: "Nigerian Naira", symbol: "₦", flag: "🇳🇬"),
    Currency(code: "BDT", name: "Bangladeshi Taka", symbol: "৳", flag: "🇧🇩"),
    Currency(code: "UAH", name: "Ukrainian Hryvnia", symbol: "₴", flag: "🇺🇦"),
    Currency(code: "QAR", name: "Qatari Riyal", symbol: "﷼", flag: "🇶🇦"),
    Currency(code: "KWD", name: "Kuwaiti Dinar", symbol: "د.ك", flag: "🇰🇼"),
    Currency(code: "COP", name: "Colombian Peso", symbol: "$", flag: "🇨🇴"),
    Currency(code: "PEN", name: "Peruvian Sol", symbol: "S/", flag: "🇵🇪"),
    Currency(code: "TWD", name: "Taiwan Dollar", symbol: "NT$", flag: "🇹🇼"),
].sorted { $0.code < $1.code }

struct CurrencyPickerView: View {
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var currencyManager: CurrencyManager
    
    var onPick: (String) -> Void = { _ in }
    
    @State private var searchText = ""
    @State private var selectedCurrency: String
    
    init(onPick: @escaping (String) -> Void = { _ in }) {
        self.onPick = onPick
        _selectedCurrency = State(initialValue: CurrencyManager.shared.currencyCode)
    }
    
    var filteredCurrencies: [Currency] {
        if searchText.isEmpty {
            return currencies
        } else {
            return currencies.filter {
                $0.code.lowercased().contains(searchText.lowercased()) ||
                $0.name.lowercased().contains(searchText.lowercased()) ||
                $0.symbol.contains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(appStyle.textSecondary)
                            .font(.system(size: 18))
                        
                        TextField("Search currency...", text: $searchText)
                            .font(.custom("Poppins-Medium", size: 16))
                            .foregroundColor(appStyle.textPrimary)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .frame(maxWidth: .infinity, alignment: .leading)

                        let hasSearch = !searchText.isEmpty
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(appStyle.textSecondary)
                                .font(.system(size: 18))
                        }
                        .frame(width: 24, height: 24)
                        .opacity(hasSearch ? 1 : 0)
                        .allowsHitTesting(hasSearch)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(appStyle.surface)
                    )
                    .padding()
                    
                    // Currency List
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(filteredCurrencies) { currency in
                                CurrencyRow(
                                    currency: currency,
                                    isSelected: currency.code == selectedCurrency,
                                    action: {
                                        selectCurrency(currency)
                                    }
                                )
                                
                                if currency != filteredCurrencies.last {
                                    Divider()
                                        .padding(.leading, 70)
                                }
                            }
                        }
                        .background(appStyle.cardBackground)
                        .cornerRadius(16)
                        .padding(.horizontal)
                    }
                    
                    if filteredCurrencies.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundColor(appStyle.textTertiary)
                            
                            Text("No currencies found")
                                .font(.custom("Poppins-SemiBold", size: 18))
                                .foregroundColor(appStyle.textSecondary)
                            
                            Text("Try a different search term")
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundColor(appStyle.textTertiary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                    }
                }
            }
            .navigationTitle("Select Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(appStyle.accent)
                    .font(.custom("Poppins-Medium", size: 16))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        saveCurrency()
                    }
                    .foregroundColor(appStyle.accent)
                    .font(.custom("Poppins-SemiBold", size: 16))
                }
            }
        }
    }
    
    private func selectCurrency(_ currency: Currency) {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        selectedCurrency = currency.code
    }
    
    private func saveCurrency() {
        // Update currency manager
        currencyManager.currencyCode = selectedCurrency
        
        // Call onPick closure
        onPick(selectedCurrency)
        
        // Success haptic
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        dismiss()
    }
}

struct CurrencyRow: View {
    @Environment(\.appStyle) var appStyle
    
    let currency: Currency
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Flag and Code
                HStack(spacing: 8) {
                    Text(currency.flag)
                        .font(.system(size: 32))
                    
                    Text(currency.code)
                        .font(.custom("Poppins-Bold", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                        .frame(width: 50, alignment: .leading)
                }
                
                // Currency details
                VStack(alignment: .leading, spacing: 4) {
                    Text(currency.name)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                    
                    Text("Symbol: \(currency.symbol)")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                // Checkmark
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(appStyle.success)
                }
            }
            .padding()
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("\(currency.name), \(currency.code), symbol \(currency.symbol)")
        .accessibilityHint(isSelected ? "Currently selected" : "Double tap to select")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    CurrencyPickerView(onPick: { code in
        print("Selected currency: \(code)")
    })
    .environmentObject(CurrencyManager.shared)
    .environment(\.appStyle, .light)
}

