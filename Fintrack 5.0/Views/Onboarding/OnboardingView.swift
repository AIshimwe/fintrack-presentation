import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var onboardingManager: OnboardingManager
    @Environment(\.appStyle) var appStyle
    
    private func onboardingPages(appStyle: AppTheme) -> [OnboardingPage] {
        [
            OnboardingPage(
                title: TranslationKeys.Onboarding.welcomeTitle.localized,
                subtitle: TranslationKeys.Onboarding.welcomeSubtitle.localized,
                description: TranslationKeys.Onboarding.welcomeDescription.localized,
                icon: "creditcard.fill",
                color: appStyle.success
            ),
            OnboardingPage(
                title: TranslationKeys.Onboarding.trackTitle.localized,
                subtitle: TranslationKeys.Onboarding.trackSubtitle.localized,
                description: TranslationKeys.Onboarding.trackDescription.localized,
                icon: "chart.line.uptrend.xyaxis",
                color: appStyle.accent
            ),
            OnboardingPage(
                title: TranslationKeys.Onboarding.budgetTitle.localized,
                subtitle: TranslationKeys.Onboarding.budgetSubtitle.localized,
                description: TranslationKeys.Onboarding.budgetDescription.localized,
                icon: "target",
                color: appStyle.warning
            ),
            OnboardingPage(
                title: TranslationKeys.Onboarding.insightsTitle.localized,
                subtitle: TranslationKeys.Onboarding.insightsSubtitle.localized,
                description: TranslationKeys.Onboarding.insightsDescription.localized,
                icon: "chart.pie.fill",
                color: appStyle.accent
            )
        ]
    }
    
    var body: some View {
        ZStack {
            // Background
            appStyle.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages(appStyle: appStyle).count, id: \.self) { index in
                        OnboardingPageView(page: onboardingPages(appStyle: appStyle)[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Bottom Section
                VStack(spacing: 24) {
                    // Page Indicators
                    HStack(spacing: 8) {
                        ForEach(0..<onboardingPages(appStyle: appStyle).count, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? appStyle.accent : appStyle.textTertiary)
                                .frame(width: index == currentPage ? 12 : 8, height: index == currentPage ? 12 : 8)
                                .animation(.easeInOut(duration: 0.2), value: currentPage)
                        }
                    }
                    
                    // Navigation Buttons
                    HStack(spacing: 16) {
                        if currentPage > 0 {
                            Button(action: {
                                withAnimation {
                                    currentPage -= 1
                                }
                            }) {
                                Text(TranslationKeys.Onboarding.previous.localized)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            }
                            .font(.custom("Poppins", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(appStyle.textSecondary)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(appStyle.surface)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(appStyle.textTertiary, lineWidth: 1)
                                    )
                            )
                        }
                        
                        Button(action: {
                            if currentPage < onboardingPages(appStyle: appStyle).count - 1 {
                                withAnimation { currentPage += 1 }
                            } else { onboardingManager.nextStep() }
                        }) {
                            Text(currentPage == onboardingPages(appStyle: appStyle).count - 1 ? TranslationKeys.Onboarding.getStarted.localized : TranslationKeys.Onboarding.next.localized)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .font(.custom("Poppins", size: 16, relativeTo: .body))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(appStyle.accent)
                        )
                        .shadow(color: appStyle.accent.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    @State private var currentPage = 0
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: page.icon)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(page.color)
            }
            
            // Text Content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.custom("Poppins", size: 28, relativeTo: .title))
                    .fontWeight(.bold)
                    .foregroundColor(appStyle.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.custom("Poppins", size: 20, relativeTo: .title2))
                    .fontWeight(.semibold)
                    .foregroundColor(appStyle.accent)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.custom("Poppins", size: 16, relativeTo: .body))
                    .fontWeight(.regular)
                    .foregroundColor(appStyle.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(OnboardingManager())
        .environment(\.appStyle, .light)
}
