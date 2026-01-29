import SwiftUI

struct TermsAndConditionsView: View {
    @EnvironmentObject var onboardingManager: OnboardingManager
    @Environment(\.appStyle) var appStyle
    
    @State private var hasAgreed = false
    
    private var termsText: String {
        switch onboardingManager.selectedLanguage {
        case .english:
            return """
            TERMS AND CONDITIONS
            
            Welcome to FinTrack Mobile. These terms and conditions govern your use of our mobile application.
            
            1. ACCEPTANCE OF TERMS
            By downloading, installing, or using FinTrack Mobile, you agree to be bound by these terms and conditions.
            
            2. DESCRIPTION OF SERVICE
            FinTrack Mobile is a personal finance management application that allows users to track income, expenses, and budgets.
            
            3. USER RESPONSIBILITIES
            - You are responsible for maintaining the confidentiality of your account information
            - You agree to provide accurate and complete information
            - You are responsible for all activities that occur under your account
            
            4. PRIVACY AND DATA
            - We collect and process personal data in accordance with our Privacy Policy
            - Financial data is stored locally on your device
            - We do not share your personal financial information with third parties
            
            5. LIMITATION OF LIABILITY
            FinTrack Mobile is provided "as is" without warranties of any kind. We are not liable for any damages arising from the use of our service.
            
            6. MODIFICATIONS
            We reserve the right to modify these terms at any time. Continued use of the app constitutes acceptance of modified terms.
            
            7. TERMINATION
            We may terminate or suspend access to our service immediately, without prior notice, for any reason.
            
            8. GOVERNING LAW
            These terms shall be governed by and construed in accordance with applicable laws.
            
            By agreeing to these terms, you acknowledge that you have read, understood, and agree to be bound by all the terms and conditions outlined above.
            """
        case .french:
            return """
            CONDITIONS D'UTILISATION
            
            Bienvenue sur FinTrack Mobile. Ces conditions d'utilisation régissent votre utilisation de notre application mobile.
            
            1. ACCEPTATION DES CONDITIONS
            En téléchargeant, installant ou utilisant FinTrack Mobile, vous acceptez d'être lié par ces conditions d'utilisation.
            
            2. DESCRIPTION DU SERVICE
            FinTrack Mobile est une application de gestion de finances personnelles qui permet aux utilisateurs de suivre leurs revenus, dépenses et budgets.
            
            3. RESPONSABILITÉS DE L'UTILISATEUR
            - Vous êtes responsable du maintien de la confidentialité des informations de votre compte
            - Vous acceptez de fournir des informations exactes et complètes
            - Vous êtes responsable de toutes les activités qui se produisent sous votre compte
            
            4. CONFIDENTIALITÉ ET DONNÉES
            - Nous collectons et traitons les données personnelles conformément à notre Politique de confidentialité
            - Les données financières sont stockées localement sur votre appareil
            - Nous ne partageons pas vos informations financières personnelles avec des tiers
            
            5. LIMITATION DE RESPONSABILITÉ
            FinTrack Mobile est fourni "tel quel" sans garanties d'aucune sorte. Nous ne sommes pas responsables des dommages résultant de l'utilisation de notre service.
            
            6. MODIFICATIONS
            Nous nous réservons le droit de modifier ces conditions à tout moment. L'utilisation continue de l'application constitue l'acceptation des conditions modifiées.
            
            7. RÉSILIATION
            Nous pouvons résilier ou suspendre l'accès à notre service immédiatement, sans préavis, pour quelque raison que ce soit.
            
            8. LOI APPLICABLE
            Ces conditions sont régies et interprétées conformément aux lois applicables.
            
            En acceptant ces conditions, vous reconnaissez avoir lu, compris et accepté d'être lié par toutes les conditions d'utilisation décrites ci-dessus.
            """
        }
    }
    
    var body: some View {
        ZStack {
            appStyle.background
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text(TranslationKeys.Terms.title.localized)
                            .font(.custom("Poppins", size: 24, relativeTo: .title))
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(TranslationKeys.Terms.subtitle.localized)
                            .font(.custom("Poppins", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(appStyle.textSecondary)
                    }
                    .padding(.top, 20)
                    
                    // Terms Text
                    ScrollView {
                        Text(termsText)
                            .font(.custom("Poppins", size: 14, relativeTo: .body))
                            .fontWeight(.regular)
                            .foregroundColor(.primary)
                            .lineLimit(nil)
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(appStyle.surface)
                                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    // Agreement Checkbox
                    HStack(spacing: 16) {
                        Button(action: {
                            hasAgreed.toggle()
                        }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(hasAgreed ? appStyle.accent : appStyle.surface)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(hasAgreed ? appStyle.accent : appStyle.textTertiary, lineWidth: 2)
                                    )
                                
                                if hasAgreed {
                                    Image(systemName: "checkmark")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Text(TranslationKeys.Terms.agreement.localized)
                            .font(.custom("Poppins", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // Continue Button
                    Button(action: {
                        onboardingManager.nextStep()
                    }) {
                        HStack(spacing: 12) {
                            Text(TranslationKeys.Terms.continueButton.localized)
                                .font(.custom("Poppins", size: 18, relativeTo: .body))
                                .fontWeight(.semibold)
                            
                            Image(systemName: "arrow.right")
                                .font(.title3)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(hasAgreed ? appStyle.accent : appStyle.textTertiary)
                        )
                        .shadow(color: hasAgreed ? appStyle.accent.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                    }
                    .disabled(!hasAgreed)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
    }


#Preview {
    TermsAndConditionsView()
        .environmentObject(OnboardingManager())
        .environment(\.appStyle, .light)
}
