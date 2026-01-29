import SwiftUI

@MainActor
class OnboardingManager: ObservableObject {
    @Published var currentStep: OnboardingStep = .languageSelection
    @Published var selectedLanguage: Language = LanguageManager.shared.currentLanguage
    
    enum OnboardingStep {
        case languageSelection
        case introduction
        case terms
        case complete
    }
    
    func nextStep() {
        switch currentStep {
        case .languageSelection:
            currentStep = .introduction
        case .introduction:
            currentStep = .terms
        case .terms:
            currentStep = .complete
            // Persist onboarding completion
            UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        case .complete:
            break
        }
    }
    
    func previousStep() {
        switch currentStep {
        case .languageSelection:
            break
        case .introduction:
            currentStep = .languageSelection
        case .terms:
            currentStep = .introduction
        case .complete:
            currentStep = .terms
        }
    }
    
    func reset() {
        currentStep = .languageSelection
        selectedLanguage = LanguageManager.shared.currentLanguage
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
    }
    
    func setLanguage(_ language: Language) {
        selectedLanguage = language
        LanguageManager.shared.setLanguage(language)
    }
}
