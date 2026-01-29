import SwiftUI

struct ProfilePage: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userManager: UserManager
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.appStyle) var appStyle
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showLanguagePicker = false
    @State private var showPrivacy = false
    @State private var showTerms = false
    @State private var showCurrencyPicker = false
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage? = nil
    @State private var showTOTPSetup = false
    @State private var householdId: String = ""
    @State private var cachedProfileImage: UIImage? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                if isDesktopLayout {
                    desktopContent
                } else {
                    ScrollView {
                        AdaptivePageContainer {
                            VStack(spacing: 24) {
                                profileHeaderSection
                                if canManageHousehold {
                                    householdSection
                                }
                                settingsSection
                                accountSection
                                adminSection
                                logoutButton

                                Spacer(minLength: 40)
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle(TranslationKeys.Profile.title.localized)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showLanguagePicker) {
                LanguagePickerView()
            }
            .sheet(isPresented: $showCurrencyPicker) {
                CurrencyPickerView(onPick: { code in
                    currencyManager.currencyCode = code
                    authVM.updatePreferredCurrency(code)
                })
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage)
                    .onDisappear {
                        if let img = selectedImage, let data = img.jpegData(compressionQuality: 0.85) {
                            let filename = saveProfileImage(data: data)
                            authVM.updateProfileImage(filename: filename)
                        }
                    }
            }
            .sheet(isPresented: $showTOTPSetup) {
                if let email = authVM.session?.email ?? authVM.profile?.email {
                    TOTPSetupView(
                        email: email,
                        issuer: "FinTrack",
                        onComplete: { secret in
                            authVM.finalizeTOTPEnrollment(secret: secret)
                            showTOTPSetup = false
                        },
                        onCancel: {
                            showTOTPSetup = false
                        }
                    )
                    .presentationDetents([.large])
                    .interactiveDismissDisabled()
                }
            }
            .onAppear {
                householdId = UserDefaults.standard.string(forKey: "currentHouseholdId") ?? ""
                authVM.refreshHouseholdContext()
                cachedProfileImage = loadProfileImage(filename: authVM.profile?.profileImageFilename)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    householdId = UserDefaults.standard.string(forKey: "currentHouseholdId") ?? ""
                }
            }
            .onChange(of: authVM.profile?.profileImageFilename ?? "") { _ in
                cachedProfileImage = loadProfileImage(filename: authVM.profile?.profileImageFilename)
            }
            .onChange(of: selectedImage) { newImage in
                if let newImage {
                    cachedProfileImage = newImage
                }
            }
        }
    }

    private var isDesktopLayout: Bool {
        LayoutMode.isDesktopLayout(horizontalSizeClass)
    }

    private var desktopContent: some View {
        GeometryReader { proxy in
            HStack(alignment: .top, spacing: 16) {
                DesktopPanel(title: TranslationKeys.Profile.title.localized) {
                    ScrollView {
                        VStack(spacing: 16) {
                            profileHeaderSection
                            if canManageHousehold {
                                householdSection
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                DesktopPanel(title: TranslationKeys.Profile.settings.localized) {
                    ScrollView {
                        VStack(spacing: 16) {
                            settingsSection
                            accountSection
                            adminSection
                            logoutButton
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }
    
    // MARK: - View Components
    
    private var profileHeaderSection: some View {
        VStack(spacing: 20) {
            // Profile Picture
            ZStack {
                Circle()
                    .fill(appStyle.accent.opacity(0.15))
                    .frame(width: 100, height: 100)
                if let img = cachedProfileImage ?? selectedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                } else {
                    Text(userInitials())
                        .font(.custom("Poppins-Bold", size: 36))
                        .foregroundColor(appStyle.accent)
                }
            }
            Button("Change Photo") { showImagePicker = true }
                .font(.custom("Poppins-Medium", size: 14))
                .foregroundColor(appStyle.accent)
            
            // User Info
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text(authVM.session?.displayName ?? "User")
                        .font(.custom("Poppins-Bold", size: 24))
                        .foregroundColor(.primary)
                    if let role = authVM.profile?.role {
                        Text(role == .admin ? "Admin" : "User")
                            .font(.custom("Poppins-SemiBold", size: 12))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(role == .admin ? appStyle.accent : appStyle.surface)
                            .foregroundColor(role == .admin ? .white : appStyle.textSecondary)
                            .cornerRadius(8)
                    }
                }
                
                Text(authVM.session?.email ?? "")
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
    
    private var settingsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Profile.settings.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                darkModeToggle
                languageSetting
                currencySetting
                notificationSettings
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var householdSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Household")
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack(spacing: 16) {
                    Image(systemName: "person.3.fill")
                        .font(.title2)
                        .foregroundColor(appStyle.accent)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Household Code")
                            .font(.custom("Poppins-Medium", size: 16))
                            .foregroundColor(.primary)
                        Text(householdId.isEmpty ? "Not available yet" : householdId)
                            .font(.custom("Poppins-Regular", size: 12))
                            .foregroundColor(appStyle.textSecondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    
                    Spacer()
                    
                    if !householdId.isEmpty {
                        Button(action: {
                            UIPasteboard.general.string = householdId
                        }) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(appStyle.accent)
                        }
                    } else {
                        Button(action: {
                            authVM.refreshHouseholdContext()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                                householdId = UserDefaults.standard.string(forKey: "currentHouseholdId") ?? ""
                            }
                        }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(appStyle.accent)
                        }
                    }
                }
                .padding()
                .background(appStyle.surface)
                .cornerRadius(12)
                
                Text("Share this code with members so they can join your household.")
                    .font(.custom("Poppins-Regular", size: 12))
                    .foregroundColor(appStyle.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }

    private var canManageHousehold: Bool {
        let role = UserDefaults.standard.string(forKey: "currentHouseholdRole") ?? ""
        return role.isEmpty || role == "admin"
    }
    
    private var darkModeToggle: some View {
        HStack(spacing: 16) {
            Image(systemName: "moon.fill")
                .font(.title2)
                .foregroundColor(appStyle.accent)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(TranslationKeys.Profile.darkMode.localized)
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(.primary)
                Text("Choose light or dark appearance")
                    .font(.custom("Poppins-Regular", size: 14))
                    .foregroundColor(appStyle.textSecondary)
            }
            
            Spacer()
            
            Toggle(
                "",
                isOn: Binding(
                    get: { authVM.prefersDarkMode },
                    set: { authVM.setDarkMode($0) }
                )
            )
                .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
        }
        .padding()
        .background(appStyle.surface)
        .cornerRadius(12)
    }
    
    private var languageSetting: some View {
        Button(action: { showLanguagePicker = true }) {
            HStack(spacing: 16) {
                Image(systemName: "globe")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(TranslationKeys.Profile.language.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(languageManager.currentLanguage.displayName)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var currencySetting: some View {
        Button(action: { showCurrencyPicker = true }) {
            HStack(spacing: 16) {
                Image(systemName: "dollarsign.circle")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Currency")
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(currencyManager.currencyCode)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var notificationSettings: some View {
        NavigationLink(destination: NotificationSettingsView()) {
            HStack(spacing: 16) {
                Image(systemName: "bell.fill")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(TranslationKeys.Profile.notifications.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(TranslationKeys.Profile.notificationsDescription.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var accountSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text(TranslationKeys.Profile.account.localized)
                    .font(.custom("Poppins-SemiBold", size: 20))
                    .foregroundColor(.primary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                changePasswordButton
                privacyPolicyButton
                termsOfServiceButton
                mfaSettings
            }
        }
        .padding()
        .background(appStyle.cardBackground)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
    
    private var changePasswordButton: some View {
        Button(action: {
            // TODO: Implement change password
        }) {
            HStack(spacing: 16) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(TranslationKeys.Profile.changePassword.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(TranslationKeys.Profile.changePasswordDescription.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var privacyPolicyButton: some View {
        Button(action: { showPrivacy = true }) {
            HStack(spacing: 16) {
                Image(systemName: "hand.raised.fill")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(TranslationKeys.Profile.privacyPolicy.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(TranslationKeys.Profile.privacyPolicyDescription.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showPrivacy) {
            PrivacyPolicyView()
                .environmentObject(OnboardingManager())
        }
    }
    
    private var termsOfServiceButton: some View {
        Button(action: { showTerms = true }) {
            HStack(spacing: 16) {
                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(appStyle.accent)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(TranslationKeys.Profile.termsOfService.localized)
                        .font(.custom("Poppins-Medium", size: 16))
                        .foregroundColor(.primary)
                    Text(TranslationKeys.Profile.termsOfServiceDescription.localized)
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(appStyle.textSecondary)
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showTerms) {
            TermsAndConditionsView()
                .environmentObject(OnboardingManager())
        }
    }
    
    @ViewBuilder
    private var mfaSettings: some View {
        if let profile = authVM.profile {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "lock.shield.fill")
                        .font(.title2)
                        .foregroundColor(appStyle.accent)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Authenticator App")
                            .font(.custom("Poppins-Medium", size: 16))
                            .foregroundColor(.primary)
                        Text(profile.hasTOTP ? "TOTP-based MFA is enabled" : "Add an extra layer of security")
                            .font(.custom("Poppins-Regular", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                    }
                    Spacer()
                }
                
                if profile.hasTOTP {
                    Button("Disable Authenticator") {
                        authVM.disableTOTP()
                    }
                    .font(.custom("Poppins-SemiBold", size: 14))
                    .foregroundColor(appStyle.error)
                } else {
                    Button("Set up Authenticator") {
                        showTOTPSetup = true
                    }
                    .font(.custom("Poppins-SemiBold", size: 14))
                    .foregroundColor(appStyle.accent)
                }
            }
            .padding()
            .background(appStyle.surface)
            .cornerRadius(12)
        }
    }
    
    @ViewBuilder
    private var adminSection: some View {
        if authVM.isAdmin {
            VStack(spacing: 12) {
                HStack {
                    Text("Administration")
                        .font(.custom("Poppins-SemiBold", size: 20))
                        .foregroundColor(.primary)
                    Spacer()
                }
                NavigationLink(destination: ManageUsersView()) {
                    HStack(spacing: 16) {
                        Image(systemName: "person.3.fill")
                            .font(.title2)
                            .foregroundColor(appStyle.accent)
                            .frame(width: 24)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Manage Users")
                                .font(.custom("Poppins-Medium", size: 16))
                                .foregroundColor(.primary)
                            Text("View and change user roles")
                                .font(.custom("Poppins-Regular", size: 14))
                                .foregroundColor(appStyle.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(appStyle.textSecondary)
                    }
                    .padding()
                    .background(appStyle.surface)
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding()
            .background(appStyle.cardBackground)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
        }
    }
    
    private var logoutButton: some View {
        Button(action: {
            authVM.logout()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(TranslationKeys.Profile.logout.localized)
                    .font(.custom("Poppins-SemiBold", size: 18))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(appStyle.error)
            )
            .shadow(color: appStyle.error.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .padding(.horizontal)
    }

    private func saveProfileImage(data: Data) -> String? {
        let name = "profile_\(UUID().uuidString).jpg"
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(name)
        do { try data.write(to: url, options: .atomic); return name } catch { return nil }
    }

    private func loadProfileImage(filename: String?) -> UIImage? {
        guard let filename, !filename.isEmpty else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }
    
    private func userInitials() -> String {
        let name = (authVM.session?.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "U" }
        let parts = name.split(separator: " ")
        let initials = parts.prefix(2).compactMap { $0.first }.map { String($0) }.joined()
        return initials.isEmpty ? "U" : initials
    }
}

// MARK: - Language Picker View
struct LanguagePickerView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(TranslationKeys.Profile.language.localized)
                        .font(.custom("Poppins-SemiBold", size: 20))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button(TranslationKeys.Common.done.localized) {
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.primary)
                }
                .padding()
                .background(Color.white)
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(appStyle.textTertiary.opacity(0.3)),
                    alignment: .bottom
                )
                
                // Language Options
                VStack(spacing: 0) {
                    ForEach(Language.allCases, id: \.self) { language in
                        Button(action: {
                            languageManager.setLanguage(language)
                            dismiss()
                        }) {
                            HStack(spacing: 16) {
                                Text(language.flag)
                                    .font(.title)
                                
                                Text(language.displayName)
                                    .font(.custom("Poppins-Medium", size: 18))
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if languageManager.currentLanguage == language {
                                    Image(systemName: "checkmark")
                                        .font(.title3)
                                        .foregroundColor(appStyle.primary)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(Color.white)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if language != Language.allCases.last {
                            Divider()
                                .padding(.leading, 60)
                        }
                    }
                }
                .background(Color.white)
                
                Spacer()
            }
            .background(appStyle.background)
        }
    }
}

// MARK: - Currency Picker
// Note: Full implementation moved to Views/Components/CurrencyPickerView.swift

// MARK: - Manage Users (Admin-only)
struct ManageUsersView: View {
    @Environment(\.appStyle) var appStyle
    private var users: [AppUser] { UserStore.shared.loadUsers() }
    @State private var selected: AppUser? = nil
    var body: some View {
        List(users) { user in
            HStack {
                VStack(alignment: .leading) {
                    Text(user.fullName)
                        .font(.custom("Poppins-Medium", size: 16))
                    Text(user.email)
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                }
                Spacer()
                Text(user.role == .admin ? "Admin" : "User")
                    .font(.custom("Poppins-SemiBold", size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(appStyle.surface)
                    .cornerRadius(8)
            }
            .contentShape(Rectangle())
            .onTapGesture { selected = user }
        }
        .sheet(item: $selected) { user in
            RoleEditorView(user: user)
        }
        .navigationTitle("Manage Users")
    }
}

private struct RoleEditorView: View, Identifiable {
    let id = UUID()
    @Environment(\.dismiss) var dismiss
    var user: AppUser
    @State private var role: UserRole
    init(user: AppUser) {
        self.user = user
        _role = State(initialValue: user.role)
    }
    var body: some View {
        NavigationView {
            Form {
                Picker("Role", selection: $role) {
                    ForEach(UserRole.allCases) { r in
                        Text(r.rawValue.capitalized).tag(r)
                    }
                }
            }
            .navigationTitle(user.fullName)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var updated = user
                        updated.role = role
                        try? UserStore.shared.upsertUser(updated)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}

#Preview {
    ProfilePage()
        .environmentObject(AuthViewModel())
        .environmentObject(UserManager())
        .environmentObject(LanguageManager.shared)
        .environment(\.appStyle, .light)
}


