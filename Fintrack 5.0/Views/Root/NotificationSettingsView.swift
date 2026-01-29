//
//  NotificationSettingsView.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import SwiftUI

struct NotificationSettingsView: View {
    @EnvironmentObject var notificationService: NotificationService
    @Environment(\.appStyle) var appStyle
    @EnvironmentObject var currencyManager: CurrencyManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingEmailAlert = false
    @State private var emailAlertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Email Settings Section
                        VStack(spacing: 16) {
                            HStack {
                                Text("Email Settings")
                                    .font(.custom("Poppins-SemiBold", size: 20))
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                // Email Notifications Toggle
                                HStack(spacing: 16) {
                                    Image(systemName: "envelope.fill")
                                        .font(.title2)
                                        .foregroundColor(appStyle.accent)
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Email Notifications")
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(.primary)
                                        Text("Enable or disable all email notifications")
                                            .font(.custom("Poppins-Regular", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $notificationService.settings.emailNotificationsEnabled)
                                        .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
                                        .onChange(of: notificationService.settings.emailNotificationsEnabled) {
                                            notificationService.saveSettings()
                                        }
                                }
                                .padding()
                                .background(appStyle.surface)
                                .cornerRadius(12)
                                
                                // Email Address
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Email Address")
                                        .font(.custom("Poppins-Medium", size: 16))
                                        .foregroundColor(.primary)
                                    
                                    TextField("Enter your email address", text: $notificationService.settings.emailAddress)
                                        .font(.custom("Poppins-Regular", size: 16))
                                        .foregroundColor(.primary)
                                        .keyboardType(.emailAddress)
                                        .autocapitalization(.none)
                                        .padding()
                                        .background(appStyle.surface)
                                        .cornerRadius(12)
                                        .onChange(of: notificationService.settings.emailAddress) {
                                            notificationService.saveSettings()
                                        }
                                }
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        
                        // Transaction Alerts Section
                        VStack(spacing: 16) {
                            HStack {
                                Text("Transaction Alerts")
                                    .font(.custom("Poppins-SemiBold", size: 20))
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                // Large Transaction Alert
                                VStack(spacing: 12) {
                                    HStack(spacing: 16) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .font(.title2)
                                            .foregroundColor(appStyle.warning)
                                            .frame(width: 24)
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Large Transaction Alert")
                                                .font(.custom("Poppins-Medium", size: 16))
                                                .foregroundColor(.primary)
                                            Text("Get notified when a transaction exceeds a certain amount")
                                                .font(.custom("Poppins-Regular", size: 14))
                                                .foregroundColor(appStyle.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Toggle("", isOn: $notificationService.settings.largeTransactionEnabled)
                                            .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
                                            .onChange(of: notificationService.settings.largeTransactionEnabled) {
                                                notificationService.saveSettings()
                                            }
                                    }
                                    
                                    if notificationService.settings.largeTransactionEnabled {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Threshold Amount")
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundColor(appStyle.textSecondary)
                                            
                                            HStack(spacing: 8) {
                                                Text(currencyManager.currencySymbol)
                                                    .font(.custom("Poppins-Bold", size: 18))
                                                    .foregroundColor(.primary)
                                                
                                                TextField("1000.00", value: $notificationService.settings.largeTransactionThreshold, format: .number)
                                                    .font(.custom("Poppins-Bold", size: 18))
                                                    .foregroundColor(.primary)
                                                    .keyboardType(.decimalPad)
                                                    .onChange(of: notificationService.settings.largeTransactionThreshold) {
                                                        notificationService.saveSettings()
                                                    }
                                            }
                                            .padding()
                                            .background(appStyle.surface)
                                            .cornerRadius(12)
                                        }
                                    }
                                }
                                .padding()
                                .background(appStyle.surface)
                                .cornerRadius(12)
                                
                                // Low Balance Alert
                                VStack(spacing: 12) {
                                    HStack(spacing: 16) {
                                        Image(systemName: "arrow.down.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(appStyle.error)
                                            .frame(width: 24)
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Low Balance Alert")
                                                .font(.custom("Poppins-Medium", size: 16))
                                                .foregroundColor(.primary)
                                            Text("Get notified when your balance drops below a threshold")
                                                .font(.custom("Poppins-Regular", size: 14))
                                                .foregroundColor(appStyle.textSecondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Toggle("", isOn: $notificationService.settings.lowBalanceEnabled)
                                            .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
                                            .onChange(of: notificationService.settings.lowBalanceEnabled) {
                                                notificationService.saveSettings()
                                            }
                                    }
                                    
                                    if notificationService.settings.lowBalanceEnabled {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Minimum Balance")
                                                .font(.custom("Poppins-Medium", size: 14))
                                                .foregroundColor(appStyle.textSecondary)
                                            
                                            HStack(spacing: 8) {
                                                Text(currencyManager.currencySymbol)
                                                    .font(.custom("Poppins-Bold", size: 18))
                                                    .foregroundColor(.primary)
                                                
                                                TextField("100.00", value: $notificationService.settings.lowBalanceThreshold, format: .number)
                                                    .font(.custom("Poppins-Bold", size: 18))
                                                    .foregroundColor(.primary)
                                                    .keyboardType(.decimalPad)
                                                    .onChange(of: notificationService.settings.lowBalanceThreshold) {
                                                        notificationService.saveSettings()
                                                    }
                                            }
                                            .padding()
                                            .background(appStyle.surface)
                                            .cornerRadius(12)
                                        }
                                    }
                                }
                                .padding()
                                .background(appStyle.surface)
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        
                        // Budget Alerts Section
                        VStack(spacing: 16) {
                            HStack {
                                Text("Budget Alerts")
                                    .font(.custom("Poppins-SemiBold", size: 20))
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                // Budget Alert Toggle
                                HStack(spacing: 16) {
                                    Image(systemName: "chart.pie.fill")
                                        .font(.title2)
                                        .foregroundColor(appStyle.accent)
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Budget Alerts")
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(.primary)
                                        Text("Get notified when approaching or exceeding budget limits")
                                            .font(.custom("Poppins-Regular", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $notificationService.settings.budgetAlertEnabled)
                                        .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
                                        .onChange(of: notificationService.settings.budgetAlertEnabled) {
                                            notificationService.saveSettings()
                                        }
                                }
                                .padding()
                                .background(appStyle.surface)
                                .cornerRadius(12)
                                
                                if notificationService.settings.budgetAlertEnabled {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Warning Threshold")
                                            .font(.custom("Poppins-Medium", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                        
                                        HStack(spacing: 8) {
                                            Text("Alert when")
                                                .font(.custom("Poppins-Regular", size: 16))
                                                .foregroundColor(.primary)
                                            
                                            TextField("0.8", value: $notificationService.settings.budgetWarningPercentage, format: .number)
                                                .font(.custom("Poppins-Bold", size: 18))
                                                .foregroundColor(.primary)
                                                .keyboardType(.decimalPad)
                                                .onChange(of: notificationService.settings.budgetWarningPercentage) {
                                                    notificationService.saveSettings()
                                                }
                                            
                                            Text("of budget is used")
                                                .font(.custom("Poppins-Regular", size: 16))
                                                .foregroundColor(.primary)
                                        }
                                        .padding()
                                        .background(appStyle.surface)
                                        .cornerRadius(12)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        
                        // Weekly Summary Section
                        VStack(spacing: 16) {
                            HStack {
                                Text("Weekly Summary")
                                    .font(.custom("Poppins-SemiBold", size: 20))
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                            
                            VStack(spacing: 12) {
                                // Weekly Summary Toggle
                                HStack(spacing: 16) {
                                    Image(systemName: "calendar.badge.clock")
                                        .font(.title2)
                                        .foregroundColor(appStyle.success)
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Weekly Summary")
                                            .font(.custom("Poppins-Medium", size: 16))
                                            .foregroundColor(.primary)
                                        Text("Receive a weekly summary of your spending")
                                            .font(.custom("Poppins-Regular", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $notificationService.settings.weeklySummaryEnabled)
                                        .toggleStyle(SwitchToggleStyle(tint: appStyle.accent))
                                        .onChange(of: notificationService.settings.weeklySummaryEnabled) {
                                            notificationService.saveSettings()
                                        }
                                }
                                .padding()
                                .background(appStyle.surface)
                                .cornerRadius(12)
                                
                                if notificationService.settings.weeklySummaryEnabled {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Summary Day")
                                            .font(.custom("Poppins-Medium", size: 14))
                                            .foregroundColor(appStyle.textSecondary)
                                        
                                        Picker("Day of Week", selection: $notificationService.settings.weeklySummaryDay) {
                                            Text("Monday").tag(1)
                                            Text("Tuesday").tag(2)
                                            Text("Wednesday").tag(3)
                                            Text("Thursday").tag(4)
                                            Text("Friday").tag(5)
                                            Text("Saturday").tag(6)
                                            Text("Sunday").tag(7)
                                        }
                                        .pickerStyle(.menu)
                                        .onChange(of: notificationService.settings.weeklySummaryDay) {
                                            notificationService.saveSettings()
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(appStyle.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
                        
                        // Test Email Button
                        Button(action: testEmailSettings) {
                            HStack(spacing: 12) {
                                Image(systemName: "paperplane.fill")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                Text("Test Email Settings")
                                    .font(.custom("Poppins-SemiBold", size: 18))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(appStyle.accent)
                            )
                            .shadow(color: appStyle.accent.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(.horizontal)
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle("Notification Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.custom("Poppins-Medium", size: 16))
                    .foregroundColor(appStyle.textSecondary)
                }
            }
        }
        .alert("Email Test", isPresented: $showingEmailAlert) {
            Button("OK") { }
        } message: {
            Text(emailAlertMessage)
        }
    }
    
    private func testEmailSettings() {
        guard !notificationService.settings.emailAddress.isEmpty else {
            emailAlertMessage = "Please enter an email address first."
            showingEmailAlert = true
            return
        }
        
        guard notificationService.settings.emailNotificationsEnabled else {
            emailAlertMessage = "Please enable email notifications first."
            showingEmailAlert = true
            return
        }
        
        Task {
            do {
                try await EmailService.shared.sendCustomEmail(
                    to: notificationService.settings.emailAddress,
                    subject: "🧪 FinTrack Email Test",
                    body: """
                    <html>
                    <body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
                        <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
                            <h2 style="color: #19376D;">Email Test Successful!</h2>
                            <p>Your email notifications are working correctly.</p>
                            <p>You will now receive alerts for:</p>
                            <ul>
                                <li>Large transactions</li>
                                <li>Low balance warnings</li>
                                <li>Budget alerts</li>
                                <li>Weekly summaries</li>
                            </ul>
                            <p style="color: #666; font-size: 12px; margin-top: 30px;">
                                This is a test email from FinTrack.
                            </p>
                        </div>
                    </body>
                    </html>
                    """
                )
                
                await MainActor.run {
                    emailAlertMessage = "Test email sent successfully! Check your inbox."
                    showingEmailAlert = true
                }
            } catch {
                await MainActor.run {
                    emailAlertMessage = "Failed to send test email: \(error.localizedDescription)"
                    showingEmailAlert = true
                }
            }
        }
    }
}

#Preview {
    NotificationSettingsView()
        .environmentObject(NotificationService.shared)
        .environment(\.appStyle, .light)
}
