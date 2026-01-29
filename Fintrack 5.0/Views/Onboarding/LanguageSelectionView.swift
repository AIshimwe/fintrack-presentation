import SwiftUI

struct LanguageSelectionView: View {
    @EnvironmentObject var onboardingManager: OnboardingManager
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    appStyle.primary,
                    appStyle.primary.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // App Logo and Title
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(appStyle.accent)
                            .frame(width: 120, height: 120)
                            .shadow(color: appStyle.accent.opacity(0.3), radius: 20, x: 0, y: 10)
                        
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 50, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text(TranslationKeys.App.name.localized)
                            .font(.custom("Poppins", size: 36, relativeTo: .largeTitle))
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text(TranslationKeys.App.tagline.localized)
                            .font(.custom("Poppins", size: 18, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                
                Spacer()
                
                // Language Selection
                VStack(spacing: 20) {
                    Text(TranslationKeys.Onboarding.chooseLanguage.localized)
                        .font(.custom("Poppins", size: 20, relativeTo: .title2))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    VStack(spacing: 16) {
                        ForEach(Language.allCases, id: \.self) { language in
                            Button(action: {
                                onboardingManager.setLanguage(language)
                            }) {
                                HStack(spacing: 16) {
                                    Text(language.flag)
                                        .font(.title)
                                    
                                    Text(language.displayName)
                                        .font(.custom("Poppins", size: 18, relativeTo: .body))
                                        .fontWeight(.medium)
                                    
                                    Spacer()
                                    
                                    if onboardingManager.selectedLanguage == language {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(appStyle.accent)
                                            .font(.title2)
                                    }
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 20)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(onboardingManager.selectedLanguage == language ? .white : .white.opacity(0.1))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(onboardingManager.selectedLanguage == language ? appStyle.accent : .clear, lineWidth: 2)
                                )
                                .foregroundColor(onboardingManager.selectedLanguage == language ? appStyle.primary : .white)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                
                Spacer()
                
                // Continue Button
                Button(action: {
                    onboardingManager.nextStep()
                }) {
                    HStack(spacing: 12) {
                        Text(TranslationKeys.Common.continueText.localized)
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
                            .fill(appStyle.accent)
                    )
                    .shadow(color: appStyle.accent.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    LanguageSelectionView()
        .environmentObject(OnboardingManager())
        .environment(\.appStyle, .light)
}
