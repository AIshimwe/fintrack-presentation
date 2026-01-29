import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.appStyle) var appStyle
    
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var phoneNumber = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var showSuccess = false
    @State private var headerOffset: CGFloat = -20
    @State private var headerOpacity: Double = 0
    @State private var passwordValidation: PasswordValidationResult = .empty
    @State private var householdMode: SignupHouseholdMode = .create
    @State private var householdCode: String = ""
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 28) {
                    // Animated Logo
                    AnimatedLogo()
                        .padding(.top, 20)
                    
                    // Header
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.custom("Poppins-Bold", size: 28))
                            .foregroundColor(appStyle.textPrimary)
                        
                        Text("Join FinTrack to start managing your finances")
                            .font(.custom("Poppins-Medium", size: 15))
                            .foregroundColor(appStyle.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .offset(y: headerOffset)
                    .opacity(headerOpacity)
                    .onAppear {
                        // Check if reduce motion is enabled
                        let reduceMotion = UIAccessibility.isReduceMotionEnabled
                        
                        if reduceMotion {
                            headerOffset = 0
                            headerOpacity = 1.0
                        } else {
                            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                                headerOffset = 0
                                headerOpacity = 1.0
                            }
                        }
                    }
            
                    // Form Fields with staggered animation
                    VStack(spacing: 20) {
                        // Full Name Field
                        AnimatedFormField(
                            label: "Full Name",
                            placeholder: "Enter your full name",
                            text: $fullName,
                            delay: 0.4
                        )
                        
                        // Email Field
                        AnimatedFormField(
                            label: "Email",
                            placeholder: "Enter your email",
                            text: $email,
                            keyboard: .emailAddress,
                            delay: 0.46
                        )
                        
                        // Phone Number Field
                        AnimatedFormField(
                            label: "Phone Number",
                            placeholder: "Enter your phone number",
                            text: $phoneNumber,
                            keyboard: .phonePad,
                            delay: 0.5
                        )
                        
                        // Password Field
                        AnimatedFormField(
                            label: "Password",
                            placeholder: "Create a password",
                            text: $password,
                            isPassword: true,
                            isSecure: $showPassword,
                            delay: 0.52,
                            trailingIcon: {
                                AnyView(
                                    Button(action: { showPassword.toggle() }) {
                                        Image(systemName: showPassword ? "eye" : "eye.slash")
                                            .foregroundColor(appStyle.textSecondary)
                                            .font(.system(size: 16, weight: .medium))
                                    }
                                    .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                                )
                            }
                        )
                        
                        PasswordRequirementList(result: passwordValidation)
                            .padding(.horizontal, 4)
                        
                        // Confirm Password Field
                        AnimatedFormField(
                            label: "Confirm Password",
                            placeholder: "Confirm your password",
                            text: $confirmPassword,
                            isPassword: true,
                            isSecure: $showConfirmPassword,
                            delay: 0.58,
                            trailingIcon: {
                                AnyView(
                                    Button(action: { showConfirmPassword.toggle() }) {
                                        Image(systemName: showConfirmPassword ? "eye" : "eye.slash")
                                            .foregroundColor(appStyle.textSecondary)
                                            .font(.system(size: 16, weight: .medium))
                                    }
                                    .accessibilityLabel(showConfirmPassword ? "Hide password" : "Show password")
                                )
                            }
                        )
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Account Role")
                                .font(.custom("Poppins-SemiBold", size: 16))
                                .foregroundColor(appStyle.textPrimary)
                            
                            Picker("Role", selection: $householdMode) {
                                Text("Admin (Full Access)").tag(SignupHouseholdMode.create)
                                Text("Member (Limited Access)").tag(SignupHouseholdMode.join)
                            }
                            .pickerStyle(.segmented)
                            
                            if householdMode == .join {
                                AnimatedFormField(
                                    label: "Access Code",
                                    placeholder: "Enter admin access code",
                                    text: $householdCode,
                                    delay: 0.62
                                )
                                Text("Ask an admin for the access code to join.")
                                    .font(.custom("Poppins-Regular", size: 12))
                                    .foregroundColor(appStyle.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
            
                    // Error Message
                    if !authVM.authError.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(appStyle.error)
                                .font(.system(size: 16))
                            Text(authVM.authError)
                                .font(.custom("Poppins-Medium", size: 14))
                                .foregroundColor(appStyle.error)
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(appStyle.error.opacity(0.1))
                        )
                        .padding(.horizontal, 24)
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    // Animated Sign Up Button
                    AnimatedButton(
                        title: TranslationKeys.Auth.signUp.localized.capitalized,
                        icon: "person.badge.plus",
                        isLoading: authVM.isLoading,
                        isDisabled: fullName.isEmpty || email.isEmpty || phoneNumber.isEmpty || password.isEmpty || confirmPassword.isEmpty || !passwordValidation.isValid || (householdMode == .join && householdCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty),
                        action: handleSignUp
                    )
                    .padding(.horizontal, 24)
            
                    // Terms and Privacy
                    VStack(spacing: 8) {
                        Text("By creating an account, you agree to our")
                            .font(.custom("Poppins-Regular", size: 12))
                            .foregroundColor(appStyle.textSecondary)
                        
                        HStack(spacing: 4) {
                            Button("Terms of Service") {
                                // TODO: Show terms
                            }
                            .font(.custom("Poppins-Medium", size: 12))
                            .foregroundColor(appStyle.accent)
                            
                            Text("and")
                                .font(.custom("Poppins-Regular", size: 12))
                                .foregroundColor(appStyle.textSecondary)
                            
                            Button("Privacy Policy") {
                                // TODO: Show privacy policy
                            }
                            .font(.custom("Poppins-Medium", size: 12))
                            .foregroundColor(appStyle.accent)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
            .focusable(true)
            
            // Success overlay with confetti
            if showSuccess {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .transition(.opacity)
                    
                    VStack(spacing: 24) {
                        SuccessCheckmark()
                        
                        Text("Welcome to FinTrack!")
                            .font(.custom("Poppins-Bold", size: 24))
                            .foregroundColor(.white)
                        
                        Text(authVM.signupSuccessMessage ?? "")
                            .font(.custom("Poppins-Medium", size: 16))
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .transition(.scale.combined(with: .opacity))
                    
                    ConfettiView()
                        .allowsHitTesting(false)
                }
            }
        }
        .onChange(of: authVM.signupSuccessMessage) {
            guard authVM.signupSuccessMessage != nil, authVM.authError.isEmpty else { return }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showSuccess = true
            }
            
            // Auto-dismiss success screen and return to login
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.4)) {
                    showSuccess = false
                }
                NotificationCenter.default.post(name: .authNavigateToLogin, object: nil)
                authVM.signupSuccessMessage = nil
                clearForm()
            }
        }
        .onChange(of: password) {
            passwordValidation = PasswordPolicy.evaluate(password: password, email: email)
        }
        .onChange(of: email) {
            passwordValidation = PasswordPolicy.evaluate(password: password, email: email)
        }
    }
    
    private func handleSignUp() {
        // Validate passwords match
        guard password == confirmPassword else {
            authVM.authError = "Passwords do not match"
            // Add a shake animation for error
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            return
        }
        
        // Trigger signup
        authVM.signup(
            fullName: fullName,
            email: email,
            phoneNumber: phoneNumber,
            password: password,
            householdMode: householdMode,
            householdCode: householdCode
        )
    }
    
    private func clearForm() {
        fullName = ""
        email = ""
        phoneNumber = ""
        password = ""
        confirmPassword = ""
        householdCode = ""
        householdMode = .create
    }
}

struct PasswordRequirementList: View {
    let result: PasswordValidationResult
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(result.requirements) { requirement in
                HStack(spacing: 8) {
                    Image(systemName: requirement.isSatisfied ? "checkmark.circle.fill" : "exclamationmark.circle")
                        .foregroundColor(requirement.isSatisfied ? .green : .secondary)
                        .font(.system(size: 14, weight: .semibold))
                    Text(requirement.title)
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(requirement.isSatisfied ? .green : .secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SignUpView()
        .environmentObject(AuthViewModel())
        .environment(\.appStyle, .light)
}




