//
//  LanguageManager.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import Foundation
import SwiftUI

enum Language: String, CaseIterable {
    case english = "en"
    case french = "fr"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .french: return "Français"
        }
    }
    
    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .french: return "🇫🇷"
        }
    }
}

@MainActor
class LanguageManager: ObservableObject {
    static let shared = LanguageManager()
    
    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "selectedLanguage")
        }
    }
    
    private init() {
        let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        self.currentLanguage = Language(rawValue: savedLanguage) ?? .english
    }
    
    func setLanguage(_ language: Language) {
        currentLanguage = language
    }
}

// Currency management per-user
@MainActor
final class CurrencyManager: ObservableObject {
    static let shared = CurrencyManager()
    @Published var currencyCode: String {
        didSet { UserDefaults.standard.set(currencyCode, forKey: "preferredCurrencyCode") }
    }
    private init() {
        currencyCode = UserDefaults.standard.string(forKey: "preferredCurrencyCode") ?? (Locale.current.currency?.identifier ?? "USD")
    }
    func format(amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        
        if let symbol = formatter.currencySymbol, !symbol.trimmingCharacters(in: .whitespaces).isEmpty {
            if symbol.count > 1 && !symbol.hasSuffix(" ") {
                formatter.currencySymbol = symbol + " "
            }
        }
        
        return formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.2f", amount)
    }

    var currencySymbol: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        let symbol = formatter.currencySymbol ?? currencyCode
        return symbol.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? currencyCode : symbol
    }
}

// MARK: - Translation Keys
struct TranslationKeys {
    // MARK: - Common
    struct Common {
        static let continueText = "continue"
        static let cancel = "cancel"
        static let save = "save"
        static let delete = "delete"
        static let edit = "edit"
        static let done = "done"
        static let back = "back"
        static let next = "next"
        static let previous = "previous"
        static let loading = "loading"
        static let error = "error"
        static let success = "success"
        static let warning = "warning"
        static let info = "info"
    }
    
    // MARK: - App
    struct App {
        static let name = "app_name"
        static let tagline = "app_tagline"
        static let welcome = "welcome"
        static let welcomeBack = "welcome_back"
    }
    
    // MARK: - Authentication
    struct Auth {
        static let signIn = "sign_in"
        static let signUp = "sign_up"
        static let email = "email"
        static let password = "password"
        static let confirmPassword = "confirm_password"
        static let forgotPassword = "forgot_password"
        static let resetPassword = "reset_password"
        static let createAccount = "create_account"
        static let alreadyHaveAccount = "already_have_account"
        static let dontHaveAccount = "dont_have_account"
        static let signInToContinue = "sign_in_to_continue"
        static let manageFinances = "manage_finances"
        static let enterEmail = "enter_email"
        static let enterPassword = "enter_password"
        static let enterConfirmPassword = "enter_confirm_password"
        static let passwordRequired = "password_required"
        static let validEmailRequired = "valid_email_required"
        static let passwordsDoNotMatch = "passwords_do_not_match"
        static let accountCreated = "account_created"
        static let loginSuccessful = "login_successful"
        static let logout = "logout"
    }
    
    // MARK: - MFA
    struct MFA {
        static let verifyEmail = "verify_email"
        static let resetPassword = "reset_password_mfa"
        static let enterOTP = "enter_otp"
        static let otpSent = "otp_sent"
        static let resendCode = "resend_code"
        static let verifyCode = "verify_code"
        static let codeExpired = "code_expired"
        static let invalidCode = "invalid_code"
        static let newPassword = "new_password"
        static let confirmNewPassword = "confirm_new_password"
        static let passwordResetSuccess = "password_reset_success"
    }
    
    // MARK: - Dashboard
    struct Dashboard {
        static let home = "home"
        static let transactions = "transactions"
        static let budget = "budget"
        static let stats = "stats"
        static let profile = "profile"
        static let addTransaction = "add_transaction"
        static let totalBalance = "total_balance"
        static let monthlyIncome = "monthly_income"
        static let monthlyExpenses = "monthly_expenses"
        static let recentTransactions = "recent_transactions"
        static let viewAll = "view_all"
        static let financialSummary = "financial_summary"
        static let quickActions = "quick_actions"
        static let thisMonth = "this_month"
        static let exportToCSV = "export_to_csv"
        static let recentActivity = "recent_activity"
        static let seeAll = "see_all"
        static let noActivityThisMonth = "no_activity_this_month"
        static let addFirstTransaction = "add_first_transaction"
    }
    
    // MARK: - Transactions
    struct Transactions {
        static let income = "income"
        static let expense = "expense"
        static let amount = "amount"
        static let category = "category"
        static let date = "date"
        static let notes = "notes"
        static let type = "type"
        static let addNew = "add_new"
        static let editTransaction = "edit_transaction"
        static let deleteTransaction = "delete_transaction"
        static let transactionDetails = "transaction_details"
        static let noTransactions = "no_transactions"
        static let filterTransactions = "filter_transactions"
        static let allTransactions = "all_transactions"
        static let thisMonth = "this_month"
        static let lastMonth = "last_month"
        static let thisYear = "this_year"
        static let searchTransactions = "search_transactions"
        static let noTransactionsFound = "no_transactions_found"
        static let tryAdjustingSearch = "try_adjusting_search"
        static let close = "close"
    }
    
    // MARK: - Budget
    struct Budget {
        static let monthlyBudget = "monthly_budget"
        static let categoryBudget = "category_budget"
        static let setBudget = "set_budget"
        static let budgetAmount = "budget_amount"
        static let spent = "spent"
        static let remaining = "remaining"
        static let overBudget = "over_budget"
        static let editBudget = "edit_budget"
        static let saveBudget = "save_budget"
        static let cancelEdit = "cancel_edit"
        static let setMonthlyBudget = "set_monthly_budget"
        static let budgetSummary = "budget_summary"
        static let totalBudget = "total_budget"
        static let categoryBudgets = "category_budgets"
        static let noExpensesRecorded = "no_expenses_recorded"
        static let addExpenseTransactions = "add_expense_transactions"
    }
    
    
    
    // MARK: - Terms and Conditions
    struct Terms {
        static let title = "terms_title"
        static let subtitle = "terms_subtitle"
        static let content = "terms_content"
        static let agreement = "terms_agreement"
        static let continueButton = "terms_continue"
    }
    
    // MARK: - Statistics
    struct Stats {
        static let title = "stats_title"
        static let financialSummary = "stats_financial_summary"
        static let income = "stats_income"
        static let expenses = "stats_expenses"
        static let balance = "stats_balance"
        static let expensesByCategory = "stats_expenses_by_category"
        static let noExpenseData = "stats_no_expense_data"
        static let addExpenseTransactions = "stats_add_expense_transactions"
        static let monthlyTrend = "stats_monthly_trend"
        static let noTrendData = "stats_no_trend_data"
        static let addTransactionsMonths = "stats_add_transactions_months"
        static let dailySpendingPattern = "stats_daily_spending_pattern"
        static let noDailyData = "stats_no_daily_data"
        static let addTransactionsDaily = "stats_add_transactions_daily"
    }
    
    // MARK: - Greetings
    struct Greetings {
        static let goodMorning = "greeting_morning"
        static let goodAfternoon = "greeting_afternoon"
        static let goodEvening = "greeting_evening"
        static let welcomeBack = "greeting_welcome_back"
    }
    
    // MARK: - Onboarding
    struct Onboarding {
        static let welcomeTitle = "onboarding_welcome_title"
        static let welcomeSubtitle = "onboarding_welcome_subtitle"
        static let welcomeDescription = "onboarding_welcome_description"
        static let trackTitle = "onboarding_track_title"
        static let trackSubtitle = "onboarding_track_subtitle"
        static let trackDescription = "onboarding_track_description"
        static let budgetTitle = "onboarding_budget_title"
        static let budgetSubtitle = "onboarding_budget_subtitle"
        static let budgetDescription = "onboarding_budget_description"
        static let insightsTitle = "onboarding_insights_title"
        static let insightsSubtitle = "onboarding_insights_subtitle"
        static let insightsDescription = "onboarding_insights_description"
        static let previous = "onboarding_previous"
        static let next = "onboarding_next"
        static let getStarted = "onboarding_get_started"
        static let chooseLanguage = "onboarding_choose_language"
        static let skip = "skip"
        static let nextStep = "next_step"
        static let previousStep = "previous_step"
        static let complete = "complete"
    }
    
    // MARK: - Profile
    struct Profile {
        static let title = "profile_title"
        static let settings = "profile_settings"
        static let account = "profile_account"
        static let darkMode = "profile_dark_mode"
        static let darkModeDescription = "profile_dark_mode_description"
        static let language = "profile_language"
        static let notifications = "profile_notifications"
        static let notificationsDescription = "profile_notifications_description"
        static let changePassword = "profile_change_password"
        static let changePasswordDescription = "profile_change_password_description"
        static let privacyPolicy = "profile_privacy_policy"
        static let privacyPolicyDescription = "profile_privacy_policy_description"
        static let termsOfService = "profile_terms_of_service"
        static let termsOfServiceDescription = "profile_terms_of_service_description"
        static let logout = "profile_logout"
        static let about = "about"
        static let version = "version"
        static let support = "support"
        static let privacy = "privacy"
        static let terms = "terms"
        static let switchThemes = "switch_themes"
        static let currentLanguage = "current_language"
        static let manageNotifications = "manage_notifications"
        static let appInfo = "app_info"
        static let signOut = "sign_out"
    }
    
    // MARK: - Calendar
    struct Calendar {
        static let january = "calendar_january"
        static let february = "calendar_february"
        static let march = "calendar_march"
        static let april = "calendar_april"
        static let may = "calendar_may"
        static let june = "calendar_june"
        static let july = "calendar_july"
        static let august = "calendar_august"
        static let september = "calendar_september"
        static let october = "calendar_october"
        static let november = "calendar_november"
        static let december = "calendar_december"
    }
    
    // MARK: - Transaction Categories
    struct Categories {
        static let food = "category_food"
        static let transportation = "category_transportation"
        static let entertainment = "category_entertainment"
        static let shopping = "category_shopping"
        static let healthcare = "category_healthcare"
        static let education = "category_education"
        static let utilities = "category_utilities"
        static let rent = "category_rent"
        static let salary = "category_salary"
        static let freelance = "category_freelance"
        static let investment = "category_investment"
        static let other = "category_other"
    }
}

// MARK: - Translation System
struct LocalizedString {
    @MainActor
    static func translate(_ key: String, language: Language? = nil) -> String {
        let selectedLanguage = language ?? LanguageManager.shared.currentLanguage
        let translations = getTranslations(for: selectedLanguage)
        return translations[key] ?? key
    }
    
    private static func getTranslations(for language: Language) -> [String: String] {
        switch language {
        case .english:
            return englishTranslations
        case .french:
            return frenchTranslations
        }
    }
}

// MARK: - English Translations
private let englishTranslations: [String: String] = [
    // Common
    "continue": "Continue",
    "cancel": "Cancel",
    "save": "Save",
    "delete": "Delete",
    "edit": "Edit",
    "done": "Done",
    "back": "Back",
    "next": "Next",
    "previous": "Previous",
    "loading": "Loading...",
    "error": "Error",
    "success": "Success",
    "warning": "Warning",
    "info": "Info",
    
    // App
    "app_name": "FinTrack",
    "app_tagline": "Your finances, simplified",
    "welcome": "Welcome",
    "welcome_back": "Welcome Back",
    
    // Authentication
    "sign_in": "Sign In",
    "sign_up": "Sign Up",
    "email": "Email",
    "password": "Password",
    "confirm_password": "Confirm Password",
    "forgot_password": "Forgot Password?",
    "reset_password": "Reset Password",
    "create_account": "Create Account",
    "already_have_account": "Already have an account?",
    "dont_have_account": "Don't have an account?",
    "sign_in_to_continue": "Sign in to continue managing your finances",
    "manage_finances": "managing your finances",
    "enter_email": "Enter your email",
    "enter_password": "Enter your password",
    "enter_confirm_password": "Confirm your password",
    "password_required": "Password is required",
    "valid_email_required": "Enter a valid email",
    "passwords_do_not_match": "Passwords do not match",
    "account_created": "Account created successfully!",
    "login_successful": "Login successful!",
    "logout": "Logout",
    
    // MFA
    "verify_email": "Verify Your Email",
    "reset_password_mfa": "Reset Your Password",
    "enter_otp": "Enter the verification code sent to your email",
    "otp_sent": "Verification code sent to your email",
    "resend_code": "Resend Code",
    "verify_code": "Verify Code",
    "code_expired": "Code has expired. Please request a new one.",
    "invalid_code": "Invalid or expired code. Please try again.",
    "new_password": "New Password",
    "confirm_new_password": "Confirm New Password",
    "password_reset_success": "Password reset successful! You can now log in with your new password.",
    
    // Dashboard
    "home": "Home",
    "transactions": "Transactions",
    "budget": "Budget",
    "stats": "Stats",
    "profile": "Profile",
    "add_transaction": "Add Transaction",
    "total_balance": "Total Balance",
    "monthly_income": "Monthly Income",
    "monthly_expenses": "Monthly Expenses",
    "recent_transactions": "Recent Transactions",
    "view_all": "View All",
    "financial_summary": "Financial Summary",
    "quick_actions": "Quick Actions",
    "this_month": "This month",
    "export_to_csv": "Export to CSV",
    "recent_activity": "Recent Activity",
    "see_all": "See all",
    "no_activity_this_month": "No activity this month",
    "add_first_transaction": "Add your first transaction to get started",
    
    // Transactions
    "income": "Income",
    "expense": "Expense",
    "amount": "Amount",
    "category": "Category",
    "date": "Date",
    "notes": "Notes",
    "type": "Type",
    "add_new": "Add New",
    "edit_transaction": "Edit Transaction",
    "delete_transaction": "Delete Transaction",
    "transaction_details": "Transaction Details",
    "no_transactions": "No transactions yet",
    "filter_transactions": "Filter Transactions",
    "all_transactions": "All Transactions",
    "last_month": "Last Month",
    "this_year": "This Year",
    "search_transactions": "Search transactions...",
    "no_transactions_found": "No transactions found",
    "try_adjusting_search": "Try adjusting your search or filters",
    "close": "Close",
    
    // Budget
    "monthly_budget": "Monthly Budget",
    "category_budget": "Category Budget",
    "set_budget": "Set Budget",
    "budget_amount": "Budget Amount",
    "spent": "Spent",
    "remaining": "Remaining",
    "over_budget": "Over Budget",
    "edit_budget": "Edit Budget",
    "save_budget": "Save Budget",
    "cancel_edit": "Cancel Edit",
    "set_monthly_budget": "Set your monthly budget",
    "budget_summary": "Budget Summary",
    "total_budget": "Total Budget",
    "category_budgets": "Category Budgets",
    "no_expenses_recorded": "No expenses recorded",
    "add_expense_transactions": "Add some expense transactions to see category budgets",
    
    // Profile
    "settings": "Settings",
    "language": "Language",
    "notifications": "Notifications",
    "about": "About",
    "version": "Version",
    "support": "Support",
    "privacy": "Privacy",
    "terms": "Terms",
    "dark_mode": "Dark Mode",
    "switch_themes": "Switch between light and dark themes",
    "current_language": "English",
    "manage_notifications": "Manage your notification preferences",
    "app_info": "App Information",
    "sign_out": "Sign Out",
    
    // Onboarding
    "choose_language": "Choose your language",
    "get_started": "Get Started",
    "skip": "Skip",
    "next_step": "Next Step",
    "previous_step": "Previous Step",
    "complete": "Complete",
    
    // Terms and Conditions
    "terms_title": "Terms and Conditions",
    "terms_subtitle": "Please read and agree to continue",
    "terms_content": "By using this app, you agree to our terms and conditions. This app helps you track your personal finances securely and privately.",
    "terms_agreement": "I have read and agree to the Terms and Conditions",
    "terms_continue": "Continue to App",
    
    // Statistics
    "stats_title": "Statistics",
    "stats_financial_summary": "Financial Summary",
    "stats_income": "Income",
    "stats_expenses": "Expenses",
    "stats_balance": "Balance",
    "stats_expenses_by_category": "Expenses by Category",
    "stats_no_expense_data": "No expense data",
    "stats_add_expense_transactions": "Add some expense transactions to see category breakdown",
    "stats_monthly_trend": "Monthly Trend",
    "stats_no_trend_data": "No trend data",
    "stats_add_transactions_months": "Add transactions across multiple months to see trends",
    "stats_daily_spending_pattern": "Daily Spending Pattern",
    "stats_no_daily_data": "No daily data",
    "stats_add_transactions_daily": "Add transactions to see daily spending patterns",
    
    // Greetings
    "greeting_morning": "Good morning",
    "greeting_afternoon": "Good afternoon",
    "greeting_evening": "Good evening",
    "greeting_welcome_back": "Welcome back",
    
    // Onboarding
    "onboarding_welcome_title": "Welcome to FinTrack Mobile",
    "onboarding_welcome_subtitle": "Your personal finance companion",
    "onboarding_welcome_description": "Take control of your money with our intuitive and powerful financial tracking app.",
    "onboarding_track_title": "Track Every Penny",
    "onboarding_track_subtitle": "Complete financial visibility",
    "onboarding_track_description": "Monitor your income, expenses, and savings with detailed categorization and insights.",
    "onboarding_budget_title": "Smart Budgeting",
    "onboarding_budget_subtitle": "Stay on track",
    "onboarding_budget_description": "Set budgets, track spending patterns, and get alerts to help you achieve your financial goals.",
    "onboarding_insights_title": "Beautiful Insights",
    "onboarding_insights_subtitle": "Understand your finances",
    "onboarding_insights_description": "Visualize your spending with beautiful charts and get actionable insights to improve your financial health.",
    "onboarding_previous": "Previous",
    "onboarding_next": "Next",
    "onboarding_get_started": "Get Started",
    "onboarding_choose_language": "Choose Your Language",
    
    // Profile
    "profile_title": "Profile",
    "profile_settings": "Settings",
    "profile_account": "Account",
    "profile_dark_mode": "Dark Mode",
    "profile_dark_mode_description": "Switch between light and dark themes",
    "profile_language": "Language",
    "profile_notifications": "Notifications",
    "profile_notifications_description": "Configure email alerts and notifications",
    "profile_change_password": "Change Password",
    "profile_change_password_description": "Update your account password",
    "profile_privacy_policy": "Privacy Policy",
    "profile_privacy_policy_description": "Read our privacy policy",
    "profile_terms_of_service": "Terms of Service",
    "profile_terms_of_service_description": "Read our terms of service",
    "profile_logout": "Logout",
    
    // Calendar
    "calendar_january": "January",
    "calendar_february": "February",
    "calendar_march": "March",
    "calendar_april": "April",
    "calendar_may": "May",
    "calendar_june": "June",
    "calendar_july": "July",
    "calendar_august": "August",
    "calendar_september": "September",
    "calendar_october": "October",
    "calendar_november": "November",
    "calendar_december": "December",
    
    // Transaction Categories
    "category_food": "Food",
    "category_transportation": "Transportation",
    "category_entertainment": "Entertainment",
    "category_shopping": "Shopping",
    "category_healthcare": "Healthcare",
    "category_education": "Education",
    "category_utilities": "Utilities",
    "category_rent": "Rent",
    "category_salary": "Salary",
    "category_freelance": "Freelance",
    "category_investment": "Investment",
    "category_other": "Other"
]

// MARK: - French Translations
private let frenchTranslations: [String: String] = [
    // Common
    "continue": "Continuer",
    "cancel": "Annuler",
    "save": "Enregistrer",
    "delete": "Supprimer",
    "edit": "Modifier",
    "done": "Terminé",
    "back": "Retour",
    "next": "Suivant",
    "previous": "Précédent",
    "loading": "Chargement...",
    "error": "Erreur",
    "success": "Succès",
    "warning": "Avertissement",
    "info": "Information",
    
    // App
    "app_name": "FinTrack",
    "app_tagline": "Vos finances, simplifiées",
    "welcome": "Bienvenue",
    "welcome_back": "Bon retour",
    
    // Authentication
    "sign_in": "Se connecter",
    "sign_up": "S'inscrire",
    "email": "E-mail",
    "password": "Mot de passe",
    "confirm_password": "Confirmer le mot de passe",
    "forgot_password": "Mot de passe oublié ?",
    "reset_password": "Réinitialiser le mot de passe",
    "create_account": "Créer un compte",
    "already_have_account": "Vous avez déjà un compte ?",
    "dont_have_account": "Vous n'avez pas de compte ?",
    "sign_in_to_continue": "Connectez-vous pour continuer à gérer vos finances",
    "manage_finances": "gérer vos finances",
    "enter_email": "Entrez votre e-mail",
    "enter_password": "Entrez votre mot de passe",
    "enter_confirm_password": "Confirmez votre mot de passe",
    "password_required": "Le mot de passe est requis",
    "valid_email_required": "Entrez un e-mail valide",
    "passwords_do_not_match": "Les mots de passe ne correspondent pas",
    "account_created": "Compte créé avec succès !",
    "login_successful": "Connexion réussie !",
    "logout": "Déconnexion",
    
    // MFA
    "verify_email": "Vérifiez votre e-mail",
    "reset_password_mfa": "Réinitialisez votre mot de passe",
    "enter_otp": "Entrez le code de vérification envoyé à votre e-mail",
    "otp_sent": "Code de vérification envoyé à votre e-mail",
    "resend_code": "Renvoyer le code",
    "verify_code": "Vérifier le code",
    "code_expired": "Le code a expiré. Veuillez en demander un nouveau.",
    "invalid_code": "Code invalide ou expiré. Veuillez réessayer.",
    "new_password": "Nouveau mot de passe",
    "confirm_new_password": "Confirmer le nouveau mot de passe",
    "password_reset_success": "Réinitialisation du mot de passe réussie ! Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.",
    
    // Dashboard
    "home": "Accueil",
    "transactions": "Transactions",
    "budget": "Budget",
    "stats": "Statistiques",
    "profile": "Profil",
    "add_transaction": "Ajouter une transaction",
    "total_balance": "Solde total",
    "monthly_income": "Revenus mensuels",
    "monthly_expenses": "Dépenses mensuelles",
    "recent_transactions": "Transactions récentes",
    "view_all": "Voir tout",
    "financial_summary": "Résumé financier",
    "quick_actions": "Actions rapides",
    "this_month": "Ce mois-ci",
    "export_to_csv": "Exporter en CSV",
    "recent_activity": "Activité récente",
    "see_all": "Voir tout",
    "no_activity_this_month": "Aucune activité ce mois-ci",
    "add_first_transaction": "Ajoutez votre première transaction pour commencer",
    
    // Transactions
    "income": "Revenus",
    "expense": "Dépenses",
    "amount": "Montant",
    "category": "Catégorie",
    "date": "Date",
    "notes": "Notes",
    "type": "Type",
    "add_new": "Ajouter nouveau",
    "edit_transaction": "Modifier la transaction",
    "delete_transaction": "Supprimer la transaction",
    "transaction_details": "Détails de la transaction",
    "no_transactions": "Aucune transaction pour le moment",
    "filter_transactions": "Filtrer les transactions",
    "all_transactions": "Toutes les transactions",
    "last_month": "Le mois dernier",
    "this_year": "Cette année",
    "search_transactions": "Rechercher des transactions...",
    "no_transactions_found": "Aucune transaction trouvée",
    "try_adjusting_search": "Essayez d'ajuster votre recherche ou vos filtres",
    "close": "Fermer",
    
    // Budget
    "monthly_budget": "Budget mensuel",
    "category_budget": "Budget par catégorie",
    "set_budget": "Définir le budget",
    "budget_amount": "Montant du budget",
    "spent": "Dépensé",
    "remaining": "Restant",
    "over_budget": "Dépassement de budget",
    "edit_budget": "Modifier le budget",
    "save_budget": "Enregistrer le budget",
    "cancel_edit": "Annuler la modification",
    "set_monthly_budget": "Définissez votre budget mensuel",
    "budget_summary": "Résumé du budget",
    "total_budget": "Budget total",
    "category_budgets": "Budgets par catégorie",
    "no_expenses_recorded": "Aucune dépense enregistrée",
    "add_expense_transactions": "Ajoutez des transactions de dépenses pour voir les budgets par catégorie",
    
    // Profile
    "settings": "Paramètres",
    "language": "Langue",
    "notifications": "Notifications",
    "about": "À propos",
    "version": "Version",
    "support": "Support",
    "privacy": "Confidentialité",
    "terms": "Conditions",
    "dark_mode": "Mode sombre",
    "switch_themes": "Basculer entre les thèmes clair et sombre",
    "current_language": "Français",
    "manage_notifications": "Gérez vos préférences de notification",
    "app_info": "Informations de l'application",
    "sign_out": "Se déconnecter",
    
    // Onboarding
    "choose_language": "Choisissez votre langue",
    "get_started": "Commencer",
    "skip": "Passer",
    "next_step": "Étape suivante",
    "previous_step": "Étape précédente",
    "complete": "Terminer",
    
    // Terms and Conditions
    "terms_title": "Termes et Conditions",
    "terms_subtitle": "Veuillez lire et accepter pour continuer",
    "terms_content": "En utilisant cette application, vous acceptez nos termes et conditions. Cette application vous aide à suivre vos finances personnelles de manière sécurisée et privée.",
    "terms_agreement": "J'ai lu et j'accepte les Termes et Conditions",
    "terms_continue": "Continuer vers l'Application",
    
    // Statistics
    "stats_title": "Statistiques",
    "stats_financial_summary": "Résumé Financier",
    "stats_income": "Revenus",
    "stats_expenses": "Dépenses",
    "stats_balance": "Solde",
    "stats_expenses_by_category": "Dépenses par Catégorie",
    "stats_no_expense_data": "Aucune donnée de dépenses",
    "stats_add_expense_transactions": "Ajoutez des transactions de dépenses pour voir la répartition par catégorie",
    "stats_monthly_trend": "Tendance Mensuelle",
    "stats_no_trend_data": "Aucune donnée de tendance",
    "stats_add_transactions_months": "Ajoutez des transactions sur plusieurs mois pour voir les tendances",
    "stats_daily_spending_pattern": "Modèle de Dépenses Quotidiennes",
    "stats_no_daily_data": "Aucune donnée quotidienne",
    "stats_add_transactions_daily": "Ajoutez des transactions pour voir les modèles de dépenses quotidiennes",
    
    // Greetings
    "greeting_morning": "Bonjour",
    "greeting_afternoon": "Bon après-midi",
    "greeting_evening": "Bonsoir",
    "greeting_welcome_back": "Bon retour",
    
    // Onboarding
    "onboarding_welcome_title": "Bienvenue sur FinTrack Mobile",
    "onboarding_welcome_subtitle": "Votre compagnon financier personnel",
    "onboarding_welcome_description": "Prenez le contrôle de votre argent avec notre application de suivi financier intuitive et puissante.",
    "onboarding_track_title": "Suivez Chaque Centime",
    "onboarding_track_subtitle": "Visibilité financière complète",
    "onboarding_track_description": "Surveillez vos revenus, dépenses et économies avec une catégorisation détaillée et des informations.",
    "onboarding_budget_title": "Budgetisation Intelligente",
    "onboarding_budget_subtitle": "Restez sur la bonne voie",
    "onboarding_budget_description": "Définissez des budgets, suivez les habitudes de dépenses et recevez des alertes pour vous aider à atteindre vos objectifs financiers.",
    "onboarding_insights_title": "Insights Magnifiques",
    "onboarding_insights_subtitle": "Comprenez vos finances",
    "onboarding_insights_description": "Visualisez vos dépenses avec de beaux graphiques et obtenez des informations exploitables pour améliorer votre santé financière.",
    "onboarding_previous": "Précédent",
    "onboarding_next": "Suivant",
    "onboarding_get_started": "Commencer",
    "onboarding_choose_language": "Choisissez Votre Langue",
    
    // Profile
    "profile_title": "Profil",
    "profile_settings": "Paramètres",
    "profile_account": "Compte",
    "profile_dark_mode": "Mode Sombre",
    "profile_dark_mode_description": "Basculer entre les thèmes clair et sombre",
    "profile_language": "Langue",
    "profile_notifications": "Notifications",
    "profile_notifications_description": "Configurer les alertes par e-mail et les notifications",
    "profile_change_password": "Changer le Mot de Passe",
    "profile_change_password_description": "Mettre à jour le mot de passe de votre compte",
    "profile_privacy_policy": "Politique de Confidentialité",
    "profile_privacy_policy_description": "Lire notre politique de confidentialité",
    "profile_terms_of_service": "Conditions d'Utilisation",
    "profile_terms_of_service_description": "Lire nos conditions d'utilisation",
    "profile_logout": "Déconnexion",
    
    // Calendar
    "calendar_january": "Janvier",
    "calendar_february": "Février",
    "calendar_march": "Mars",
    "calendar_april": "Avril",
    "calendar_may": "Mai",
    "calendar_june": "Juin",
    "calendar_july": "Juillet",
    "calendar_august": "Août",
    "calendar_september": "Septembre",
    "calendar_october": "Octobre",
    "calendar_november": "Novembre",
    "calendar_december": "Décembre",
    
    // Transaction Categories
    "category_food": "Nourriture",
    "category_transportation": "Transport",
    "category_entertainment": "Divertissement",
    "category_shopping": "Shopping",
    "category_healthcare": "Soins de Santé",
    "category_education": "Éducation",
    "category_utilities": "Services Publics",
    "category_rent": "Loyer",
    "category_salary": "Salaire",
    "category_freelance": "Freelance",
    "category_investment": "Investissement",
    "category_other": "Autre"
]

// MARK: - SwiftUI Extension
extension String {
    @MainActor
    var localized: String {
        return LocalizedString.translate(self)
    }
}
