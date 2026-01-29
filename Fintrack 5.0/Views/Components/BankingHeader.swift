//
//  BankingHeader.swift
//  FinTrack
//
//  Created by Assistant on 26/08/2025.
//

import SwiftUI

struct BankingHeader: View {
    let title: String
    let showNotification: Bool
    let notificationCount: Int
    let onNotificationTap: (() -> Void)?
    @Environment(\.appStyle) var appStyle
    
    var body: some View {
        HStack {
            Text(title)
                .font(.custom("Poppins-Bold", size: 24))
                .foregroundColor(.white)
            
            Spacer()
            
            if showNotification {
                Button(action: {
                    onNotificationTap?()
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "bell.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        if notificationCount > 0 {
                            Circle()
                                .fill(appStyle.error)
                                .frame(width: 10, height: 10)
                                .offset(x: 12, y: -12)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(appStyle.headerBackground)
    }
}

#Preview {
    BankingHeader(
        title: "Dashboard",
        showNotification: true,
        notificationCount: 3,
        onNotificationTap: nil
    )
    .environment(\.appStyle, .light)
}

