import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var onboardingManager: OnboardingManager

    private var privacyText: String {
        switch onboardingManager.selectedLanguage {
        case .english:
            return """
            PRIVACY POLICY

            We respect your privacy. FinTrack stores your data securely and uses it only to provide app functionality such as authentication, notifications and personal finance tracking. We do not sell your data.

            • Data we collect: account information you provide, app usage diagnostics, and financial records you save in the app.
            • How we use it: to operate the app, personalize features, and improve reliability.
            • Your choices: you may delete your account data at any time from your profile; you may also disable notifications in Settings.
            """
        case .french:
            return """
            POLITIQUE DE CONFIDENTIALITÉ

            Nous respectons votre vie privée. FinTrack stocke vos données en toute sécurité et les utilise uniquement pour fournir les fonctionnalités de l'application, telles que l'authentification, les notifications et le suivi financier personnel. Nous ne vendons pas vos données.

            • Données collectées : informations de compte que vous fournissez, diagnostics d'utilisation de l'app, et enregistrements financiers que vous sauvegardez dans l'app.
            • Utilisation : faire fonctionner l'app, personnaliser les fonctionnalités et améliorer la fiabilité.
            • Vos choix : vous pouvez supprimer vos données de compte à tout moment depuis votre profil ; vous pouvez également désactiver les notifications dans Réglages.
            """
        }
    }

    var body: some View {
        ZStack {
            appStyle.background
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Text(TranslationKeys.Profile.privacyPolicy.localized)
                    .font(.custom("Poppins", size: 24, relativeTo: .title))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                ScrollView {
                    Text(privacyText)
                        .font(.custom("Poppins", size: 14, relativeTo: .body))
                        .foregroundColor(.primary)
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(appStyle.surface)
                        )
                        .padding()
                }
            }
            .padding(.top, 20)
        }
    }
}

#Preview {
    PrivacyPolicyView()
        .environmentObject(OnboardingManager())
        .environment(\.appStyle, .light)
}


