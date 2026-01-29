//
//  NotificationCenterView.swift
//  FinTrack
//
//  In-app notifications popup.
//

import SwiftUI

struct NotificationCenterView: View {
    @EnvironmentObject var notificationVM: NotificationCenterViewModel
    @Environment(\.appStyle) var appStyle
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                appStyle.background
                    .ignoresSafeArea()
                
                if notificationVM.notifications.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 48))
                            .foregroundColor(appStyle.textTertiary)
                        Text("No notifications yet")
                            .font(.custom("Poppins-SemiBold", size: 18))
                            .foregroundColor(appStyle.textPrimary)
                        Text("Alerts will appear here when something needs your attention.")
                            .font(.custom("Poppins-Regular", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                } else {
                    List {
                        ForEach(notificationVM.notifications) { notification in
                            NotificationRow(notification: notification)
                                .listRowBackground(appStyle.cardBackground)
                                .onTapGesture {
                                    notificationVM.markRead(notification)
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Mark All Read") {
                        notificationVM.markAllRead()
                    }
                    .disabled(notificationVM.unreadCount == 0)
                }
            }
        }
    }
}

struct NotificationRow: View {
    let notification: AppNotification
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(severityColor)
                .frame(width: 10, height: 10)
                .padding(.top, 6)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(notification.title)
                        .font(.custom("Poppins-SemiBold", size: 16))
                        .foregroundColor(appStyle.textPrimary)
                    Spacer()
                    Text(notification.createdAt, style: .time)
                        .font(.custom("Poppins-Regular", size: 12))
                        .foregroundColor(appStyle.textSecondary)
                }
                
                Text(notification.body)
                    .font(.custom("Poppins-Regular", size: 14))
                    .foregroundColor(appStyle.textSecondary)
                    .lineLimit(3)
                
                if notification.readAt == nil {
                    Text("Unread")
                        .font(.custom("Poppins-Medium", size: 12))
                        .foregroundColor(appStyle.accent)
                }
            }
        }
        .padding(.vertical, 6)
    }
    
    private var severityColor: Color {
        switch notification.severity {
        case .info: return appStyle.accent.opacity(0.7)
        case .warning: return appStyle.warning
        case .critical: return appStyle.error
        }
    }
}

#Preview {
    NotificationCenterView()
        .environmentObject(NotificationCenterViewModel())
        .environment(\.appStyle, .light)
}

