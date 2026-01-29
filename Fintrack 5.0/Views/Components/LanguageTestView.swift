//
//  LanguageTestView.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import SwiftUI

struct LanguageTestView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Language Test")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                Text(TranslationKeys.App.name.localized)
                    .font(.headline)
                
                Text(TranslationKeys.App.tagline.localized)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(TranslationKeys.App.welcomeBack.localized)
                    .font(.title2)
                
                Text(TranslationKeys.Auth.signInToContinue.localized)
                    .font(.body)
                    .multilineTextAlignment(.center)
                
                Text(TranslationKeys.Dashboard.home.localized)
                    .font(.headline)
                
                Text(TranslationKeys.Transactions.income.localized)
                    .font(.body)
                
                Text(TranslationKeys.Transactions.expense.localized)
                    .font(.body)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
            
            // Language Switcher
            HStack(spacing: 20) {
                Button("English") {
                    languageManager.setLanguage(.english)
                }
                .buttonStyle(.bordered)
                
                Button("Français") {
                    languageManager.setLanguage(.french)
                }
                .buttonStyle(.bordered)
            }
            
            Text("Current Language: \(languageManager.currentLanguage.displayName)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

#Preview {
    LanguageTestView()
        .environmentObject(LanguageManager.shared)
        .environment(\.appStyle, .light)
}
