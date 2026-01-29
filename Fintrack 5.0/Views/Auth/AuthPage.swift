import SwiftUI
import Foundation

struct AuthPage: View {
    @State private var isLogin = true
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showPrivacy = false
    @State private var showTerms = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    appStyle.primary,
                    appStyle.primary.opacity(0.8),
                    appStyle.primary.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                if isDesktopLayout {
                    desktopContent
                } else {
                    mobileContent
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showPrivacy) {
            PrivacyPolicyView()
                .environmentObject(OnboardingManager())
        }
        .sheet(isPresented: $showTerms) {
            TermsAndConditionsView()
                .environmentObject(OnboardingManager())
        }
        .onReceive(NotificationCenter.default.publisher(for: .authNavigateToLogin)) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                isLogin = true
            }
        }
        .onChange(of: isLogin) {
            authVM.authError = ""
        }
    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var mobileContent: some View {
        AdaptivePageContainer(maxWidth: 720) {
            // Hero Section
            VStack(spacing: 24) {
                Spacer()

                // App Logo and Title
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(appStyle.accent)
                            .frame(width: 100, height: 100)
                            .shadow(color: appStyle.accent.opacity(0.3), radius: 20, x: 0, y: 10)

                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(.white)
                    }

                    VStack(spacing: 8) {
                        Text("FinTrack")
                            .font(.custom("Poppins", size: 32, relativeTo: .largeTitle))
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("Your finances, simplified")
                            .font(.custom("Poppins", size: 16, relativeTo: .body))
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.9))
                    }
                }

                Spacer()
            }
            .frame(height: 300)

            // Auth Forms Section
            VStack(spacing: 0) {
                // Tab Switcher
                HStack(spacing: 0) {
                    Button("Sign In") {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isLogin = true
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Rectangle()
                            .fill(isLogin ? .white : Color.clear)
                    )
                    .foregroundColor(isLogin ? appStyle.primary : appStyle.textSecondary)
                    .font(.custom("Poppins-SemiBold", size: 16))

                    Button("Sign Up") {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isLogin = false
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Rectangle()
                            .fill(!isLogin ? .white : Color.clear)
                    )
                    .foregroundColor(!isLogin ? appStyle.primary : appStyle.textSecondary)
                    .font(.custom("Poppins-SemiBold", size: 16))
                }
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                )
                .cornerRadius(16)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)

                // Form Content
                if isLogin {
                    LoginView()
                } else {
                    SignUpView()
                }

                VStack(spacing: 12) {
                    if isLogin {
                        HStack(spacing: 8) {
                            Text(TranslationKeys.Auth.dontHaveAccount.localized)
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundColor(appStyle.textSecondary)

                            Button(TranslationKeys.Auth.signUp.localized.capitalized) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isLogin = false
                                }
                            }
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundColor(appStyle.accent)
                        }
                    } else {
                        HStack(spacing: 8) {
                            Text(TranslationKeys.Auth.alreadyHaveAccount.localized)
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundColor(appStyle.textSecondary)

                            Button(TranslationKeys.Auth.signIn.localized.capitalized) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isLogin = true
                                }
                            }
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundColor(appStyle.accent)
                        }
                    }
                }
                .padding(.top, 16)

                Spacer()

                // Footer: Terms & Privacy for discoverability
                VStack(spacing: 8) {
                    Button(action: { showTerms = true }) {
                        Text(TranslationKeys.Profile.termsOfService.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                    }

                    Button(action: { showPrivacy = true }) {
                        Text(TranslationKeys.Profile.privacyPolicy.localized)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                    }
                    .padding(.bottom, 16)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(appStyle.background)
                    .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: -10)
            )
        }
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(spacing: 24) {
                heroPanel
                DesktopPanel(title: isLogin ? TranslationKeys.Auth.signIn.localized : TranslationKeys.Auth.signUp.localized) {
                    authFormsSection
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(24)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
        }
    }

    private var heroPanel: some View {
        VStack(spacing: 24) {
            Spacer()
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 100, height: 100)
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(.white)
                }

                VStack(spacing: 8) {
                    Text("FinTrack")
                        .font(.custom("Poppins", size: 32, relativeTo: .largeTitle))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Text("Your finances, simplified")
                        .font(.custom("Poppins", size: 16, relativeTo: .body))
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(appStyle.primary)
        .cornerRadius(20)
    }

    private var authFormsSection: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Button("Sign In") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isLogin = true
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Rectangle()
                        .fill(isLogin ? .white : Color.clear)
                )
                .foregroundColor(isLogin ? appStyle.primary : appStyle.textSecondary)
                .font(.custom("Poppins-SemiBold", size: 16))

                Button("Sign Up") {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isLogin = false
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    Rectangle()
                        .fill(!isLogin ? .white : Color.clear)
                )
                .foregroundColor(!isLogin ? appStyle.primary : appStyle.textSecondary)
                .font(.custom("Poppins-SemiBold", size: 16))
            }
            .background(appStyle.background.opacity(0.6))
            .cornerRadius(12)
            .padding(.bottom, 16)

            if isLogin {
                LoginView()
                    .environmentObject(authVM)
            } else {
                SignUpView()
                    .environmentObject(authVM)
            }

            Spacer()

            VStack(spacing: 8) {
                Button(action: { showTerms = true }) {
                    Text(TranslationKeys.Profile.termsOfService.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }

                Button(action: { showPrivacy = true }) {
                    Text(TranslationKeys.Profile.privacyPolicy.localized)
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
            }
            .padding(.bottom, 8)
        }
    }
}

#Preview {
    AuthPage()
        .environment(\.appStyle, .light)
}


