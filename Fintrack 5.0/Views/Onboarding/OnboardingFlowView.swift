import SwiftUI

struct OnboardingFlowView: View {
    @EnvironmentObject var onboardingManager: OnboardingManager
    
    var body: some View {
        Group {
            switch onboardingManager.currentStep {
            case .languageSelection:
                LanguageSelectionView()
            case .introduction:
                OnboardingView()
            case .terms:
                TermsAndConditionsView()
            case .complete:
                ContentView()
            }
        }
    }
}

#Preview {
    OnboardingFlowView()
        .environmentObject(OnboardingManager())
}
